import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/activity_log.dart';
import '../models/agent.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/offer.dart';
import '../models/property.dart';
import '../models/property_details.dart';
import '../models/property_photo.dart';
import '../models/user_role.dart';
import '../repositories/agent_repository.dart';
import '../repositories/feature_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/offer_repository.dart';
import '../repositories/photo_repository.dart';
import '../repositories/property_repository.dart';
import '../services/connectivity_service.dart';
import 'match_notifier.dart';
import 'offer_messages.dart';
import 'property_deals.dart';
import 'record_changes.dart';
import 'single_operation.dart';

@immutable
class PropertyPage {
  const PropertyPage({
    required this.property,
    required this.agent,
    required this.featureNames,
    required this.photos,
    this.details,
    this.myOffer,
    this.history = const [],
  });

  final Property property;
  final Agent agent;
  final List<String> featureNames;
  final List<PropertyPhoto> photos;

  /// Only for those who manage the property (FR-PRP-11).
  final PropertyDetails? details;

  /// The open offer of the customer who looks at the property (BR-10).
  final Offer? myOffer;

  /// Only for the office owner.
  final List<ActivityLog> history;
}

/// One property and the operations on it (SCR-07).
class PropertyDetailProvider extends ChangeNotifier with SingleOperation {
  PropertyDetailProvider({
    required this._properties,
    required this._photos,
    required this._features,
    required this._agents,
    required this._offers,
    required this._deals,
    required this._notifications,
    required this._matches,
    required this._connectivity,
    required this._changes,
    required this._user,
    required this._id,
  }) {
    unawaited(reload());
    _subscription = _changes
        .of({RecordKind.property, RecordKind.offer})
        .listen((_) => unawaited(_follow()));
  }

  final PropertyRepository _properties;
  final PhotoRepository _photos;
  final FeatureRepository _features;
  final AgentRepository _agents;
  final OfferRepository _offers;
  final PropertyDeals _deals;
  final NotificationRepository _notifications;
  final MatchNotifier _matches;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final AppUser _user;
  final String _id;
  late final StreamSubscription<void> _subscription;
  bool _isDeleted = false;

  ViewState<PropertyPage> _state = const ViewLoading();
  ViewState<PropertyPage> get state => _state;

  /// The agent of the property, or the owner of their office.
  bool manages(Property property) =>
      property.officeId == _user.officeId &&
      (_user.role == UserRole.officeOwner || property.agentId == _user.id);

  Future<void> reload() async {
    _state = const ViewLoading();
    notify();
    try {
      final page = await _read();
      _state = ViewData(page);
      // K52: Goes on with what an interrupted run left.
      if (page.details != null) unawaited(_deals.settle(page.property, _user));
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  Future<PropertyPage> _read() async {
    final Property property;
    try {
      property = await _properties.read(_id);
    } on AppException catch (error) {
      // Does not tell whether the number exists.
      if (error.kind != AppErrorKind.permissionDenied &&
          error.kind != AppErrorKind.notFound) {
        rethrow;
      }
      throw AppException(
        AppErrorKind.notFound,
        message: 'Bu ilan yayında değil veya bulunamadı.',
      );
    }
    final isManaged = manages(property);
    final photos = _photos.all(_id);
    final agent = _agents.read(property.agentId);
    final features = _features.all();
    final details = isManaged ? _properties.readDetails(_id) : null;
    final history = isManaged && _user.role == UserRole.officeOwner
        ? _properties.history(property)
        : null;
    final offer = _user.role == UserRole.customer
        ? _offers.find(_id, _user.id)
        : null;
    await Future.wait([photos, agent, features, ?details, ?history, ?offer]);
    return PropertyPage(
      property: property,
      photos: await photos,
      agent: await agent,
      featureNames: [
        for (final feature in await features)
          if (property.content.featureIds.contains(feature.id)) feature.name,
      ],
      details: await details,
      myOffer: switch (await offer) {
        final found? when found.status.isOpen => found,
        _ => null,
      },
      history: await history ?? const [],
    );
  }

  /// Keeps the page on the screen while reading it again.
  Future<void> _follow() async {
    if (_isDeleted) return;
    try {
      _state = ViewData(await _read());
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  Future<void> changeStatus(
    Property property,
    PropertyStatus status, {
    String? note,
  }) => _write(() async {
    await _properties.changeStatus(property, status, actor: _user, note: note);
    if (!status.isOpen) await _settle();
    if (status == PropertyStatus.published) {
      unawaited(_matches.tell(property, _user));
    }
  });

  /// What closing the property ends (BR-13).
  Future<OpenDealCounts> openDealsOf(Property property) =>
      _deals.countOpen(property, _user);

  /// FR-OFR-01
  Future<void> makeOffer(Property property, int amount, String? note) =>
      runOnce(() async {
        await _connectivity.ensureOnline();
        final offer = await _offers.make(
          property,
          customer: _user,
          amount: amount,
          note: note,
        );
        _changes.report(RecordKind.offer);
        unawaited(
          sendOfferNotifications(_notifications, offer, actorId: _user.id),
        );
      });

  Future<void> transfer(Property property, Agent agent) => _write(() async {
    await _deals.ensureTransferable(property, agentId: agent.id, actor: _user);
    await _properties.transfer(property, agent, actor: _user);
    final current = await _settle();
    if (current == null) return;
    await _notifications.send(
      NewNotification(
        type: NotificationType.propertyTransferred,
        sourceId: current.id,
        recipientId: agent.id,
        actorId: _user.id,
        subject: current.content.title,
        event: '${current.revision}',
      ),
    );
  });

  /// The property is already saved, so an error here is not shown.
  Future<Property?> _settle() async {
    try {
      final current = await _properties.read(_id);
      await _deals.settle(current, _user);
      return current;
    } on AppException {
      return null;
    }
  }

  Future<void> deleteDraft(Property property) => _write(() async {
    await _properties.deleteDraft(property);
    _isDeleted = true;
  });

  Future<void> _write(Future<void> Function() action) => runOnce(() async {
    await _connectivity.ensureOnline();
    await action();
    _changes.report(RecordKind.property);
  });

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
