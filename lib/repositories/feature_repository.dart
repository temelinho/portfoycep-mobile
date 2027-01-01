import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/property_feature.dart';

/// The `property_features` collection. Read once while the app is open.
class FeatureRepository {
  FeatureRepository(this._firestore);

  final FirebaseFirestore _firestore;
  List<PropertyFeature>? _features;

  /// In the order of the form.
  Future<List<PropertyFeature>> all() async {
    if (_features case final known?) return known;
    final features = await guard(_read);
    _features = features;
    return features;
  }

  Future<List<PropertyFeature>> _read() async {
    final found = await _firestore
        .collection(Collections.propertyFeatures)
        .get();
    // Without a connection Firestore answers with an empty local cache.
    if (found.docs.isEmpty) throw AppException(AppErrorKind.network);
    return [
      for (final document in found.docs)
        PropertyFeature.fromMap(document.id, document.data()),
    ]..sort((a, b) => a.order.compareTo(b.order));
  }
}
