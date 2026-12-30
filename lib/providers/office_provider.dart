import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/office.dart';
import '../repositories/location_repository.dart';
import '../repositories/office_repository.dart';
import '../services/connectivity_service.dart';
import 'open_deals_checker.dart';
import 'session_state.dart';

/// The office of the signed-in owner or agent. Loading for other roles.
class OfficeProvider extends ChangeNotifier {
  OfficeProvider({
    required this._connectivity,
    required this._locations,
    required this._offices,
    required this._openDeals,
  });

  final ConnectivityService _connectivity;
  final LocationRepository _locations;
  final OfficeRepository _offices;
  final OpenDealsChecker _openDeals;

  String? _officeId;
  Future<void>? _saving;
  bool _isDisposed = false;

  ViewState<Office> _state = const ViewLoading();
  ViewState<Office> get state => _state;

  /// Such as `Battalgazi, Malatya`. Null until it is read.
  String? _place;
  String? get place => _place;

  bool get isBusy => _saving != null;

  String newId() => _offices.newId();

  /// Reads the office when the user joins, changes or leaves one.
  void follow(SessionState session) {
    final id = session is SessionSignedIn ? session.user.officeId : null;
    if (id == _officeId) return;
    _officeId = id;
    unawaited(retry());
  }

  Future<void> retry() async {
    final id = _officeId;
    _place = null;
    _set(const ViewLoading());
    if (id == null) return;

    ViewState<Office> result;
    try {
      result = ViewData(await _offices.read(id));
    } on AppException catch (error) {
      result = ViewError(error);
    }
    // The office may have changed while waiting.
    if (id != _officeId) return;
    _set(result);
    if (result case ViewData(:final value)) await _readPlace(value);
  }

  Future<void> _readPlace(Office office) async {
    try {
      final city = await _locations.city(office.cityId);
      final district = city.districts
          .where((district) => district.id == office.districtId)
          .firstOrNull;
      if (office.id != _officeId) return;
      _place = [?district?.name, city.name].join(', ');
      _notify();
    } on AppException {
      // The office is shown without its place.
    }
  }

  Future<void> found(Office office) => _save(() async {
    await _openDeals.ensureNone(office.ownerId);
    await _offices.found(office);
  });

  Future<void> update(Office office) => _save(() async {
    await _offices.update(office);
    if (office.id != _officeId) return;
    _set(ViewData(office));
    await _readPlace(office);
  });

  /// A second call while saving gets the running one (AR-09).
  Future<void> _save(Future<void> Function() action) {
    if (_saving case final running?) return running;
    final saving =
        Future(() async {
          await _connectivity.ensureOnline();
          await action();
        }).whenComplete(() {
          _saving = null;
          _notify();
        });
    _saving = saving;
    _notify();
    return saving;
  }

  void _set(ViewState<Office> state) {
    _state = state;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
