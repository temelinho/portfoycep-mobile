import 'package:flutter/material.dart';

import '../../core/errors/error_mapper.dart';
import '../../core/state/view_state.dart';
import '../../widgets/state_view.dart';
import 'splash_screen.dart';

/// Runs [initialize] before showing [child]. A failed start shows a message
/// and a retry button instead of closing the app.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key, required this.initialize, required this.child});

  final Future<void> Function() initialize;
  final Widget child;

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  ViewState<void> _state = const ViewLoading();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    ViewState<void> result;
    try {
      await widget.initialize();
      result = const ViewData(null);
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
      ViewData<void>() => widget.child,
      ViewError<void>(:final error) => Scaffold(
        body: SafeArea(
          child: MessageView(
            icon: Icons.cloud_off,
            message: 'Uygulama başlatılamadı. ${error.message}',
            actionLabel: 'Tekrar dene',
            onAction: _retry,
          ),
        ),
      ),
      ViewLoading<void>() || ViewEmpty<void>() => const SplashScreen(),
    };
  }
}
