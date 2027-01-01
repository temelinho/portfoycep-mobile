import 'package:cloud_firestore/cloud_firestore.dart' show Blob;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// A `property_images/{0-9}` document (K44).
@immutable
class PropertyPhoto {
  const PropertyPhoto({required this.id, required this.data});

  factory PropertyPhoto.fromMap(String id, Map<String, dynamic> map) {
    if (map case {'data': final Blob data}) {
      return PropertyPhoto(id: id, data: data.bytes);
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-image-document');
  }

  static const maxCount = 10;

  final String id;

  /// JPEG bytes, at most 200 KB.
  final Uint8List data;
}
