import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash/startup_gate.dart';

class PortfoyCepApp extends StatelessWidget {
  const PortfoyCepApp({
    super.key,
    required this.themes,
    required this.initialize,
  });

  final ThemeProvider themes;

  /// Prepares the backend before the first screen opens.
  final Future<AppDependencies> Function() initialize;

  static const _title = 'PortföyCep';
  static const _locale = Locale('tr', 'TR');

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: themes,
      child: StartupGate(
        initialize: initialize,
        // Without a navigator, so that the address in the browser stays as is.
        frame: (screen) => MaterialApp(
          title: _title,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themes.mode,
          locale: _locale,
          supportedLocales: const [_locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => screen,
        ),
        builder: (dependencies) => MultiProvider(
          providers: appProviders(dependencies),
          child: const _RoutedApp(),
        ),
      ),
    );
  }
}

class _RoutedApp extends StatefulWidget {
  const _RoutedApp();

  @override
  State<_RoutedApp> createState() => _RoutedAppState();
}

class _RoutedAppState extends State<_RoutedApp> {
  late final GoRouter _router = createRouter(context.read<SessionProvider>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: PortfoyCepApp._title,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeProvider>().mode,
      locale: PortfoyCepApp._locale,
      supportedLocales: const [PortfoyCepApp._locale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
    );
  }
}
