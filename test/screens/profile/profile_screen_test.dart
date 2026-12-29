import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/app_user.dart';

import '../../support/app_tester.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  final save = find.widgetWithText(FilledButton, 'Kaydet');

  setUp(() => harness = SessionHarness());

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  VoidCallback? onSave(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed;

  Future<void> openProfile(WidgetTester tester) async {
    await pumpSignedIn(tester, harness);
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
  }

  testWidgets('bilgiler görünür, e-posta ve rol düzenlenemez', (tester) async {
    await openProfile(tester);
    expect(find.text('0532 123 45 67'), findsOneWidget);
    // The home page below the profile shows the band as well.
    expect(find.text('E-postanızı doğrulayın'), findsOneWidget);
    expect(find.text('ayse@example.com'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Müşteri'), findsOneWidget);
  });

  testWidgets('Kaydet yalnızca değişiklik varken açıktır', (tester) async {
    await openProfile(tester);
    expect(onSave(tester), isNull);

    await tester.enterText(field('Ad soyad'), 'Ayşe Demir');
    await tester.pumpAndSettle();
    expect(onSave(tester), isNotNull);

    await tester.enterText(field('Ad soyad'), 'Ayşe Yılmaz ');
    await tester.pumpAndSettle();
    expect(onSave(tester), isNull);
  });

  testWidgets('FR-AUTH-08: ad ve telefon kaydedilir', (tester) async {
    await openProfile(tester);
    await tester.enterText(field('Ad soyad'), ' Ayşe Demir ');
    await tester.enterText(field('Telefon'), '05551112233');
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved =
        verify(() => harness.users.updateProfile(captureAny())).captured.single
            as AppUser;
    expect(saved.fullName, 'Ayşe Demir');
    expect(saved.phone, '05551112233');
    expect(find.text('Profiliniz güncellendi.'), findsOneWidget);
    expect(onSave(tester), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    expect(find.text('Ayşe Demir'), findsOneWidget);
  });

  testWidgets('hatalı değer gönderilmez', (tester) async {
    await openProfile(tester);
    await tester.enterText(field('Telefon'), '0532');
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      find.text('Telefon 05 ile başlamalı ve 11 haneli olmalı.'),
      findsOneWidget,
    );
    verifyNever(() => harness.users.updateProfile(any()));
  });

  testWidgets('sunucu hatasında yazılanlar korunur', (tester) async {
    when(() => harness.users.updateProfile(any()))
        .thenThrow(AppException(AppErrorKind.permissionDenied));
    await openProfile(tester);
    await tester.enterText(field('Ad soyad'), 'Ayşe Demir');
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Bu işlem için yetkiniz yok.'), findsOneWidget);
    expect(find.text('Ayşe Demir'), findsWidgets);
    expect(onSave(tester), isNotNull);
  });

  testWidgets('AR-20: bağlantı yokken kaydedilemez', (tester) async {
    await openProfile(tester);
    await tester.enterText(field('Ad soyad'), 'Ayşe Demir');
    harness.online.add(false);
    await tester.pumpAndSettle();
    expect(onSave(tester), isNull);
    // The text stays when the warning appears above the form.
    expect(find.text('Ayşe Demir'), findsWidgets);
  });
}
