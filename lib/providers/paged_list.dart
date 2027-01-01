import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/result_page.dart';
import '../core/state/view_state.dart';

/// A list that is read page by page (AR-16, AR-17).
class PagedList<T> extends ChangeNotifier {
  /// Reads the first page again when [changes] reports something.
  PagedList(this._read, {Stream<void>? changes}) {
    unawaited(reload());
    _changes = changes?.listen((_) => unawaited(_follow()));
  }

  final Future<ResultPage<T>> Function(Object? after) _read;

  StreamSubscription<void>? _changes;

  Object? _next;
  bool _isLoadingMore = false;
  bool _isDisposed = false;

  /// Changes when the list starts over; older answers are then left out.
  int _round = 0;

  ViewState<List<T>> _state = const ViewLoading();
  ViewState<List<T>> get state => _state;

  bool get hasMore => _next != null;

  AppException? _moreError;
  AppException? get moreError => _moreError;

  /// Starts over with the loading state.
  Future<void> reload() async {
    _state = const ViewLoading();
    _notify();
    try {
      await refresh();
    } on AppException catch (error) {
      _state = ViewError(error);
      _notify();
    }
  }

  /// Reads the first page again. The items stay on the screen meanwhile, and
  /// also when this throws an [AppException].
  Future<void> refresh() async {
    final round = ++_round;
    final ResultPage<T> page;
    try {
      page = await _read(null);
    } on AppException {
      if (round != _round) return;
      rethrow;
    }
    if (round != _round) return;
    _next = page.next;
    _moreError = null;
    _isLoadingMore = false;
    _state = page.items.isEmpty ? const ViewEmpty() : ViewData(page.items);
    _notify();
  }

  Future<void> _follow() async {
    if (_state is! ViewData<List<T>>) return reload();
    try {
      await refresh();
    } on AppException {
      // The old items stay; the refresh button shows the error.
    }
  }

  Future<void> loadMore() async {
    final next = _next;
    final state = _state;
    if (next == null || _isLoadingMore || state is! ViewData<List<T>>) return;
    final round = _round;
    _isLoadingMore = true;
    _moreError = null;
    _notify();
    try {
      final page = await _read(next);
      if (round != _round) return;
      _next = page.next;
      _state = ViewData([...state.value, ...page.items]);
    } on AppException catch (error) {
      if (round != _round) return;
      _moreError = error;
    }
    _isLoadingMore = false;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_changes?.cancel());
    super.dispose();
  }
}
