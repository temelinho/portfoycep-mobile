import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/startup_gate.dart';

class PortfoyCepApp extends StatefulWidget {
  const PortfoyCepApp({super.key, required this.initialize});

  /// Prepares the backend before the first screen opens.
  final Future<void> Function() initialize;

  @override
  State<PortfoyCepApp> createState() => _PortfoyCepAppState();
}

class _PortfoyCepAppState extends State<PortfoyCepApp> {
  final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PortföyCep',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
      builder: (context, child) =>
          StartupGate(initialize: widget.initialize, child: child!),
    );
  }
}
