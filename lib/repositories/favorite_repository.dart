import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/favorite.dart';
import '../models/property.dart';
import 'paged_query.dart';

/// The `favorites` collection (FR-SRC-07).
class FavoriteRepository {
  FavoriteRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _favorites =>
      _firestore.collection(Collections.favorites);

  DocumentReference<Map<String, dynamic>> _favorite(
    String userId,
    String propertyId,
  ) => _favorites.doc('${userId}_$propertyId');

  Future<bool> contains(String userId, String propertyId) =>
      guard(() async => (await _favorite(userId, propertyId).get()).exists);

  Future<void> add(String userId, Property property) => guard(
    () => _favorite(userId, property.id).set({
      'userId': userId,
      'propertyId': property.id,
      'propertyTitle': property.content.title,
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> remove(String userId, String propertyId) =>
      guard(() => _favorite(userId, propertyId).delete());

  /// Latest first. Closed properties stay in the list without their details.
  Future<ResultPage<Favorite>> list(String userId, {Object? after}) async {
    final page = await _favorites
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .page(after, (_, data) => data);
    return ResultPage(
      await Future.wait([for (final data in page.items) _withProperty(data)]),
      next: page.next,
    );
  }

  Future<Favorite> _withProperty(Map<String, dynamic> data) async {
    final id = '${data['propertyId']}';
    Property? property;
    try {
      property = await guard(() async {
        final found = await _firestore
            .collection(Collections.properties)
            .doc(id)
            .get();
        final data = found.data();
        return data == null ? null : Property.fromMap(id, data);
      });
    } on AppException catch (error) {
      // Security Rules hide a property that is not published.
      if (error.kind != AppErrorKind.permissionDenied) rethrow;
    }
    return Favorite.fromMap(data, property);
  }
}
