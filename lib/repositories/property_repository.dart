import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/activity_log.dart';
import '../models/agent.dart';
import '../models/app_user.dart';
import '../models/portfolio_scope.dart';
import '../models/property.dart';
import '../models/property_details.dart';
import '../models/property_filter.dart';
import 'guarded_transaction.dart';
import 'paged_query.dart';
import 'scoped_query.dart';

/// The `properties` collection with its private document and logs.
class PropertyRepository {
  PropertyRepository(this._firestore, {Random? random})
    : _random = random ?? Random.secure();

  final FirebaseFirestore _firestore;
  final Random _random;

  CollectionReference<Map<String, dynamic>> get _properties =>
      _firestore.collection(Collections.properties);

  DocumentReference<Map<String, dynamic>> _detailsOf(String id) => _properties
      .doc(id)
      .collection(Collections.propertyPrivate)
      .doc('details');

  DocumentReference<Map<String, dynamic>> _agent(String id) =>
      _firestore.collection(Collections.agents).doc(id);

  /// Made before writing, so that trying again adds one property (AR-21).
  String newId() => '${10000000 + _random.nextInt(90000000)}';

  /// Latest change first.
  Future<ResultPage<Property>> portfolio(
    PortfolioScope scope, {
    required Set<PropertyStatus> statuses,
    Object? after,
  }) => _withStatus(
    _properties.scopedTo(scope),
    statuses,
  ).orderBy('updatedAt', descending: true).page(after, Property.fromMap);

  Future<int> count(PortfolioScope scope, PropertyStatus status) =>
      guard(() async {
        final query = _withStatus(_properties.scopedTo(scope), {status});
        return (await query.count().get()).count ?? 0;
      });

  /// Published properties of every office. Reads on until a page is full,
  /// because the app leaves some of them out (K48).
  Future<ResultPage<Property>> search(
    PropertyFilter filter, {
    Object? after,
  }) async {
    final query = _searchQuery(filter);
    final found = <Property>[];
    Object? next = after;
    do {
      final page = await query.page(next, Property.fromMap);
      found.addAll(
        page.items.where((property) => filter.fitsNumbers(property.content)),
      );
      next = page.next;
    } while (next != null && found.length < 20);
    return ResultPage(found, next: next);
  }

  Query<Map<String, dynamic>> _searchQuery(PropertyFilter filter) {
    var query = _published;
    for (final (field, value) in [
      ('transactionType', filter.transactionType?.id),
      ('propertyType', filter.propertyType?.id),
      // The id of a district contains its city.
      if (filter.districtId case final id?)
        ('districtId', id)
      else
        ('cityId', filter.cityId),
      ('roomLayout', filter.roomLayout),
    ]) {
      if (value != null) query = query.where(field, isEqualTo: value);
    }
    if (filter.sort == PropertySort.newest) {
      return query.orderBy('publishedAt', descending: true);
    }
    if (filter.minPrice case final price?) {
      query = query.where('price', isGreaterThanOrEqualTo: price);
    }
    if (filter.maxPrice case final price?) {
      query = query.where('price', isLessThanOrEqualTo: price);
    }
    return query.orderBy(
      'price',
      descending: filter.sort == PropertySort.mostExpensive,
    );
  }

  Query<Map<String, dynamic>> get _published =>
      _properties.where('status', isEqualTo: PropertyStatus.published.id);

  /// The five newest properties.
  Future<List<Property>> latest() => guard(() async {
    final found = await _published
        .orderBy('publishedAt', descending: true)
        .limit(5)
        .get();
    return [
      for (final document in found.docs)
        Property.fromMap(document.id, document.data()),
    ];
  });

  /// Every property of the linked records, latest change first. An owner has
  /// a few, so they are read together.
  Future<List<Property>> ofOwner(List<String> ownerIds) => guard(() async {
    final found = await Future.wait([
      for (final id in ownerIds)
        _properties
            .where('ownerId', isEqualTo: id)
            .orderBy('updatedAt', descending: true)
            .get(),
    ]);
    return [
      for (final result in found)
        for (final document in result.docs)
          Property.fromMap(document.id, document.data()),
    ];
  });

  Future<Property> read(String id) => guard(() async {
    final data = (await _properties.doc(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Property.fromMap(id, data);
  });

  /// Null when the user may not see it, for example after it was sold.
  Future<Property?> readIfVisible(String id) async {
    try {
      return await read(id);
    } on AppException catch (error) {
      if (error.kind == AppErrorKind.permissionDenied ||
          error.kind == AppErrorKind.notFound) {
        return null;
      }
      rethrow;
    }
  }

  /// Only for those who manage the property.
  Future<PropertyDetails> readDetails(String id) => guard(() async {
    final data = (await _detailsOf(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return PropertyDetails.fromMap(data);
  });

  /// Only for the office owner.
  Future<List<ActivityLog>> history(Property property) => guard(() async {
    final found = await _firestore
        .collection(Collections.activityLogs)
        .where('officeId', isEqualTo: property.officeId)
        .where('targetId', isEqualTo: property.id)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();
    return [
      for (final document in found.docs)
        ActivityLog.fromMap(document.id, document.data()),
    ];
  });

  /// Saves the draft and raises the number on the card of the agent.
  Future<void> create({
    required String id,
    required AppUser agent,
    required PropertyContent content,
    required PropertyDetails details,
  }) => _firestore.guardedTransaction((transaction) async {
    final document = _properties.doc(id);
    final saved = (await transaction.get(document)).data();
    if (saved != null) {
      // Already done by an earlier try whose answer was lost.
      if (saved['agentId'] == agent.id) return;
      throw AppException(AppErrorKind.unknown, code: 'property-number-taken');
    }
    transaction
      ..set(document, {
        ...content.toMap(),
        'officeId': agent.officeId,
        'agentId': agent.id,
        'status': PropertyStatus.draft.id,
        'coverThumb': null,
        'imageCount': 0,
        'revision': 0,
        'acceptedOfferId': null,
        'publishedAt': null,
        'closedAt': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      })
      ..set(_detailsOf(id), {
        ...details.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    _moveCounter(transaction, agent.id, 1);
  });

  /// A new price is logged in the same transaction (K45).
  Future<void> update(
    Property property, {
    required AppUser actor,
    required PropertyContent content,
    required PropertyDetails details,
  }) => _firestore.guardedTransaction((transaction) async {
    final current = await _readOpen(transaction, property);
    final isPriceNew = content.price != current.content.price;
    transaction
      ..update(_properties.doc(property.id), {
        ...content.toMap(),
        if (isPriceNew) 'revision': current.revision + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      })
      ..update(_detailsOf(property.id), {
        ...details.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    if (isPriceNew) {
      _log(
        transaction,
        current,
        actor,
        LoggedChange.price,
        current.content.price,
        content.price,
      );
    }
  });

  /// Publishes, pauses, closes or reopens (FR-PRP-05). [note] is the reason
  /// for reopening. [alongside] belongs to the same transaction: it reads its
  /// documents first and returns its writes.
  Future<void> changeStatus(
    Property property,
    PropertyStatus status, {
    required AppUser actor,
    String? note,
    String? acceptedOfferId,
    Future<void Function()> Function(Transaction transaction)? alongside,
  }) => _firestore.guardedTransaction((transaction) async {
    final current = await _read(transaction, property.id);
    if (current.status == status && alongside == null) return;
    if (current.status != property.status) throw _changedMeanwhile();
    if (status == PropertyStatus.published && current.imageCount == 0) {
      throw AppException.rule('Yayına almak için en az bir fotoğraf ekleyin.');
    }
    if (!current.status.isOpen) {
      // BR-04: The number belongs to the card of an active agent.
      final card = (await transaction.get(_agent(current.agentId))).data();
      if (card?['status'] != AgentStatus.active.id ||
          card?['officeId'] != current.officeId) {
        throw AppException.rule(
          'Danışmanı ofisten ayrıldığı için bu ilan yeniden açılamaz.',
        );
      }
    }
    (await alongside?.call(transaction))?.call();
    transaction.update(_properties.doc(property.id), {
      'status': status.id,
      'revision': current.revision + 1,
      if (current.publishedAt == null)
        'publishedAt': FieldValue.serverTimestamp(),
      'closedAt': status.isOpen ? null : FieldValue.serverTimestamp(),
      'acceptedOfferId': acceptedOfferId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (current.status.isOpen != status.isOpen) {
      _moveCounter(transaction, current.agentId, status.isOpen ? 1 : -1);
    }
    _log(
      transaction,
      current,
      actor,
      LoggedChange.status,
      current.status.id,
      status.id,
      note: note,
    );
  });

  /// FR-PRP-09
  Future<void> transfer(
    Property property,
    Agent agent, {
    required AppUser actor,
  }) => _firestore.guardedTransaction((transaction) async {
    final current = await _readOpen(transaction, property);
    if (current.agentId == agent.id) return;
    transaction.update(_properties.doc(property.id), {
      'agentId': agent.id,
      'revision': current.revision + 1,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _moveCounter(transaction, current.agentId, -1);
    _moveCounter(transaction, agent.id, 1);
    _log(
      transaction,
      current,
      actor,
      LoggedChange.agent,
      current.agentId,
      agent.id,
    );
  });

  /// Deletes a draft with everything below it (FR-PRP-06).
  Future<void> deleteDraft(Property property) async {
    final document = _properties.doc(property.id);
    final images = await guard(
      () => document.collection(Collections.propertyImages).get(),
    );
    await _firestore.guardedTransaction((transaction) async {
      final data = (await transaction.get(document)).data();
      if (data == null) return;
      final current = Property.fromMap(property.id, data);
      if (current.status != PropertyStatus.draft) {
        throw AppException.rule('Yalnızca taslak ilan silinir.');
      }
      for (final image in images.docs) {
        transaction.delete(image.reference);
      }
      transaction
        ..delete(_detailsOf(property.id))
        ..delete(document);
      _moveCounter(transaction, current.agentId, -1);
    });
  }

  Future<Property> _read(Transaction transaction, String id) async {
    final data = (await transaction.get(_properties.doc(id))).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Property.fromMap(id, data);
  }

  Future<Property> _readOpen(Transaction transaction, Property property) async {
    final current = await _read(transaction, property.id);
    if (!current.status.isOpen) throw _changedMeanwhile();
    return current;
  }

  static AppException _changedMeanwhile() => AppException.rule(
    'İlanın durumu bu sırada değişti. Sayfayı yenileyip tekrar deneyin.',
  );

  void _moveCounter(Transaction transaction, String agentId, int step) =>
      transaction.update(_agent(agentId), {
        'openPropertyCount': FieldValue.increment(step),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  void _log(
    Transaction transaction,
    Property before,
    AppUser actor,
    LoggedChange change,
    Object oldValue,
    Object newValue, {
    String? note,
  }) => transaction.set(
    _firestore
        .collection(Collections.activityLogs)
        .doc('${before.id}_${before.revision + 1}'),
    {
      'officeId': before.officeId,
      'actorId': actor.id,
      'actorName': actor.fullName,
      'action': change.id,
      'targetType': 'property',
      'targetId': before.id,
      'oldValue': oldValue,
      'newValue': newValue,
      'note': note,
      'createdAt': FieldValue.serverTimestamp(),
    },
  );

  static Query<Map<String, dynamic>> _withStatus(
    Query<Map<String, dynamic>> query,
    Set<PropertyStatus> statuses,
  ) => statuses.length == 1
      ? query.where('status', isEqualTo: statuses.single.id)
      : query.where(
          'status',
          whereIn: [for (final status in statuses) status.id],
        );
}
