import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/property_photo.dart';
import 'guarded_transaction.dart';

/// The photos of a property. The first one is the cover, whose small copy is
/// kept in the property document (AR-26).
class PhotoRepository {
  PhotoRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _property(String id) =>
      _firestore.collection(Collections.properties).doc(id);

  CollectionReference<Map<String, dynamic>> _photos(String propertyId) =>
      _property(propertyId).collection(Collections.propertyImages);

  /// In their order on the page.
  Future<List<PropertyPhoto>> all(String propertyId) => guard(() async {
    final found = await _photos(propertyId).orderBy('order').get();
    return [
      for (final document in found.docs)
        PropertyPhoto.fromMap(document.id, document.data()),
    ];
  });

  /// Adds [photo] after [others]. [coverThumb] is needed for the first one.
  Future<void> add(
    String propertyId,
    PropertyPhoto photo, {
    required List<PropertyPhoto> others,
    Uint8List? coverThumb,
  }) => _firestore.guardedTransaction((transaction) async {
    final document = _photos(propertyId).doc(photo.id);
    // Already done by an earlier try whose answer was lost, or added on
    // another device.
    if ((await transaction.get(document)).exists) {
      throw AppException.rule(
        'Fotoğraflar bu sırada değişti. Sayfayı yeniden açın.',
      );
    }
    transaction.set(document, {
      'data': Blob(photo.data),
      'order': others.length,
    });
    _updateProperty(transaction, propertyId, others.length + 1, coverThumb);
  });

  /// Writes the order of [photos] and deletes [removed]. [coverThumb] is
  /// needed when the first photo is a different one.
  Future<void> arrange(
    String propertyId,
    List<PropertyPhoto> photos, {
    PropertyPhoto? removed,
    Uint8List? coverThumb,
  }) => _firestore.guardedTransaction((transaction) async {
    if (removed != null) {
      transaction.delete(_photos(propertyId).doc(removed.id));
    }
    for (final (order, photo) in photos.indexed) {
      transaction.update(_photos(propertyId).doc(photo.id), {'order': order});
    }
    _updateProperty(transaction, propertyId, photos.length, coverThumb);
  });

  void _updateProperty(
    Transaction transaction,
    String propertyId,
    int count,
    Uint8List? coverThumb,
  ) => transaction.update(_property(propertyId), {
    'imageCount': count,
    if (count == 0)
      'coverThumb': null
    else if (coverThumb != null)
      'coverThumb': Blob(coverThumb),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}
