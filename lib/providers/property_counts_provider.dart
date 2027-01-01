import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/portfolio_scope.dart';
import '../models/property.dart';
import '../repositories/property_repository.dart';
import 'record_changes.dart';

/// Numbers of open properties on the home page, counted by the server.
class PropertyCountsProvider extends ChangeNotifier {
  PropertyCountsProvider({
    required this._properties,
    required RecordChanges changes,
    required this._scope,
  }) {
    unawaited(reload());
    _subscription = changes
        .of({RecordKind.property, RecordKind.home})
        .listen((_) => unawaited(reload()));
  }

  final PropertyRepository _properties;
  final PortfolioScope _scope;
  late final StreamSubscription<void> _subscription;
  bool _isDisposed = false;

  /// The old numbers stay on the screen while counting again.
  ViewState<Map<PropertyStatus, int>> _state = const ViewLoading();
  ViewState<Map<PropertyStatus, int>> get state => _state;

  Future<void> reload() async {
    const open = [
      PropertyStatus.published,
      PropertyStatus.draft,
      PropertyStatus.passive,
    ];
    ViewState<Map<PropertyStatus, int>> result;
    try {
      // Future.wait keeps the type of the first error.
      final numbers = await Future.wait([
        for (final status in open) _properties.count(_scope, status),
      ]);
      result = ViewData(Map.fromIterables(open, numbers));
    } on AppException catch (error) {
      result = ViewError(error);
    }
    if (_isDisposed) return;
    _state = result;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
