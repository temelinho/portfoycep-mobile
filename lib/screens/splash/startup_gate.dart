import 'package:flutter/material.dart';

import '../../core/errors/error_mapper.dart';
import '../../core/state/view_state.dart';
import '../../widgets/state_view.dart';
import 'splash_screen.dart';

/// Runs [initialize] and gives its result to [builder]. A failed start shows
/// a message and a retry button instead of closing the app.
class StartupGate<T> extends StatefulWidget {
  const StartupGate({
    super.key,
    required this.initialize,
    required this.builder,
    required this.frame,
  });

  final Future<T> Function() initialize;
  final Widget Function(T value) builder;

  /// Puts the theme and language around the screens shown until then.
  final Widget Function(Widget screen) frame;

  @override
  State<StartupGate<T>> createState() => _StartupGateState<T>();
}

class _StartupGateState<T> extends State<StartupGate<T>> {
  ViewState<T> _state = const ViewLoading();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    ViewState<T> result;
    try {
      result = ViewData(await widget.initialize());
    } catch (error) {
      result = ViewError(toAppException(error));
    }
    if (mounted) setState(() => _state = result);
  }

  void _retry() {
    setState(() => _state = const ViewLoading());
    _start();
  }

  @override
  Widget build(BuildContext context) {
    return switch (_state) {
      ViewData<T>(:final value) => widget.builder(value),
      ViewError<T>(:final error) => widget.frame(
        Scaffold(
          body: SafeArea(
            child: MessageView(
              icon: Icons.cloud_off,
              message: 'Uygulama başlatılamadı. ${error.message}',
              actionLabel: 'Tekrar dene',
              onAction: _retry,
            ),
          ),
        ),
      ),
      ViewLoading<T>() || ViewEmpty<T>() => widget.frame(const SplashScreen()),
    };
  }
}
