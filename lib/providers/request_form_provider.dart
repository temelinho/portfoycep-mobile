import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/city.dart';
import '../models/customer_request.dart';
import '../repositories/location_repository.dart';
import '../repositories/request_repository.dart';
import '../services/connectivity_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// What the form needs before it opens.
typedef RequestFormData = ({List<City> cities, CustomerRequest? request});

/// Creates or changes a request (SCR-20).
class RequestFormProvider extends ChangeNotifier with SingleOperation {
  RequestFormProvider({
    required this._requests,
    required this._locations,
    required this._connectivity,
    required this._changes,
    required this._customerId,
    this._requestId,
  }) {
    unawaited(reload());
  }

  final RequestRepository _requests;
  final LocationRepository _locations;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final String _customerId;

  /// Null for a new request.
  final String? _requestId;

  ViewState<RequestFormData> _state = const ViewLoading();
  ViewState<RequestFormData> get state => _state;

  Future<void> reload() async {
    _state = const ViewLoading();
    notify();
    try {
      final id = _requestId;
      final cities = await _locations.cities();
      final request = id == null ? null : await _requests.read(id);
      if (request?.status == RequestStatus.closed) {
        throw AppException.rule('Kapatılmış talep düzenlenemez.');
      }
      _state = ViewData((cities: cities, request: request));
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  Future<void> save(RequestContent content) => runOnce(() async {
    await _connectivity.ensureOnline();
    final id = _requestId;
    id == null
        ? await _requests.add(_customerId, content)
        : await _requests.update(id, content);
    _changes.report(RecordKind.request);
  });
}
