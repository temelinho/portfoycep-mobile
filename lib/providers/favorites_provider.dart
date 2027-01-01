import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../models/favorite.dart';
import '../models/property.dart';
import '../repositories/favorite_repository.dart';
import '../services/connectivity_service.dart';
import 'paged_list.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// Favorites of the customer (SCR-10).
class FavoritesProvider extends PagedList<Favorite> {
  FavoritesProvider({
    required this._favorites,
    required this._connectivity,
    required this._changes,
    required this._userId,
  }) : super(
         (after) => _favorites.list(_userId, after: after),
         changes: _changes.of({RecordKind.favorite}),
       );

  final FavoriteRepository _favorites;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final String _userId;

  Future<void> remove(Favorite favorite) async {
    await _connectivity.ensureOnline();
    await _favorites.remove(_userId, favorite.propertyId);
    _changes.report(RecordKind.favorite);
  }
}

/// Whether one property is a favorite of the customer.
class FavoriteMarkProvider extends ChangeNotifier with SingleOperation {
  FavoriteMarkProvider({
    required this._favorites,
    required this._connectivity,
    required this._changes,
    required this._userId,
    required this._property,
  }) {
    unawaited(_load());
  }

  final FavoriteRepository _favorites;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final String _userId;
  final Property _property;

  /// Null until it is known.
  bool? _isFavorite;
  bool? get isFavorite => _isFavorite;

  Future<void> _load() async {
    try {
      _isFavorite = await _favorites.contains(_userId, _property.id);
      notify();
    } on AppException {
      // The property itself is more important than its mark.
    }
  }

  Future<void> toggle() => runOnce(() async {
    await _connectivity.ensureOnline();
    final isFavorite = _isFavorite ?? false;
    isFavorite
        ? await _favorites.remove(_userId, _property.id)
        : await _favorites.add(_userId, _property);
    _isFavorite = !isFavorite;
    _changes.report(RecordKind.favorite);
  });
}
