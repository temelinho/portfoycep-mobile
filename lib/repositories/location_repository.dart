import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/utils/turkish_order.dart';
import '../models/city.dart';

/// The `locations` collection: every city with its districts.
class LocationRepository {
  LocationRepository(this._firestore);

  final FirebaseFirestore _firestore;
  List<City>? _cities;

  /// In alphabetical order. Read once while the app is open, because all 81
  /// documents are needed for a form (NFR-09).
  Future<List<City>> cities() async {
    if (_cities case final known?) return known;
    final cities = await guard(_read);
    _cities = cities;
    return cities;
  }

  /// Reads a single document when the list is not needed.
  Future<City> city(String id) async {
    final known = _cities?.where((city) => city.id == id).firstOrNull;
    if (known != null) return known;
    return guard(() async {
      final snapshot = await _firestore
          .collection(Collections.locations)
          .doc(id)
          .get();
      final data = snapshot.data();
      if (data == null) throw AppException(AppErrorKind.notFound);
      return City.fromMap(id, data);
    });
  }

  Future<List<City>> _read() async {
    final snapshot = await _firestore.collection(Collections.locations).get();
    // Without a connection Firestore answers with an empty local cache.
    if (snapshot.docs.isEmpty) throw AppException(AppErrorKind.network);

    final cities = [
      for (final document in snapshot.docs)
        City.fromMap(document.id, document.data()),
    ];
    return List.unmodifiable(
      cities..sort((a, b) => compareTurkish(a.name, b.name)),
    );
  }
}
