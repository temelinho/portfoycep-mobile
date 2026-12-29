import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/theme/app_theme.dart';
import 'package:portfoycep/screens/splash/splash_screen.dart';
import 'package:portfoycep/screens/splash/startup_gate.dart';

void main() {
  /// Smallest supported screen with enlarged text (NFR-06).
  Future<void> pumpGate(
    WidgetTester tester,
    Future<void> Function() initialize,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StartupGate<void>(
        initialize: initialize,
        frame: (screen) => MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: screen,
          ),
        ),
        builder: (_) => const MaterialApp(home: Text('ilk sayfa')),
      ),
    );
  }

  testWidgets('başlatma sürerken açılış ekranı görünür', (tester) async {
    final done = Completer<void>();
    await pumpGate(tester, () => done.future);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('ilk sayfa'), findsNothing);

    done.complete();
    await tester.pump();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('ilk sayfa'), findsOneWidget);
  });

  testWidgets('hata mesajı Türkçedir, Tekrar dene yeniden başlatır', (
    tester,
  ) async {
    final attempts = [Completer<void>(), Completer<void>()];
    var count = 0;
    await pumpGate(tester, () => attempts[count++].future);

    attempts[0].completeError(
      FirebaseException(
        plugin: 'core',
        code: 'unavailable',
        message: 'raw text',
      ),
    );
    await tester.pump();
    expect(
      find.text('Uygulama başlatılamadı. İnternet bağlantısı kurulamadı.'),
      findsOneWidget,
    );
    expect(find.textContaining('raw text'), findsNothing);
    expect(find.text('ilk sayfa'), findsNothing);

    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    expect(count, 2);
    expect(find.byType(SplashScreen), findsOneWidget);

    attempts[1].complete();
    await tester.pump();
    expect(find.text('ilk sayfa'), findsOneWidget);
  });

  testWidgets('Firebase dışındaki hatada da uygulama kapanmaz', (tester) async {
    await pumpGate(tester, () async => throw UnsupportedError('raw text'));
    await tester.pump();
    expect(
      find.text('Uygulama başlatılamadı. Beklenmeyen bir hata oluştu.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
