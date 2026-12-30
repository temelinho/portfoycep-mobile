import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/city.dart';
import '../repositories/location_repository.dart';

/// Cities for a form with a city and district choice.
class LocationProvider extends ChangeNotifier {
  LocationProvider(this._locations) {
    unawaited(_load());
  }

  final LocationRepository _locations;
  bool _isDisposed = false;

  ViewState<List<City>> _state = const ViewLoading();
  ViewState<List<City>> get state => _state;

  Future<void> retry() {
    _set(const ViewLoading());
    return _load();
  }

  Future<void> _load() async {
    try {
      _set(ViewData(await _locations.cities()));
    } on AppException catch (error) {
      _set(ViewError(error));
    }
  }

  void _set(ViewState<List<City>> state) {
    if (_isDisposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
