import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/app_user.dart';
import 'package:portfoycep/widgets/user_avatar.dart';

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
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
  }

  testWidgets('bilgiler görünür, e-posta ve rol düzenlenemez', (tester) async {
    await openProfile(tester);
    expect(find.text('0532 123 45 67'), findsOneWidget);
    // The home page behind this tab shows the band as well.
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
    await tester.enterText(field('Ad soyad'), ' Fatma Demir ');
    await tester.enterText(field('Telefon'), '05551112233');
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved =
        verify(() => harness.users.updateProfile(captureAny())).captured.single
            as AppUser;
    expect(saved.fullName, 'Fatma Demir');
    expect(saved.phone, '05551112233');
    expect(find.text('Profiliniz güncellendi.'), findsOneWidget);
    expect(onSave(tester), isNull);

    await tester.tap(find.text('Ana sayfa'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, Fatma'), findsOneWidget);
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

  group('profil fotoğrafı', () {
    /// A valid PNG of one pixel, so that the avatar can draw it.
    final photo = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
      'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
    );

    When<Future<Uint8List?>> whenPicked({required bool fromCamera}) => when(
      () => harness.images.pick(
        fromCamera: fromCamera,
        maxBytes: 20 * 1024,
        size: 256,
      ),
    );

    Uint8List? shown(WidgetTester tester) =>
        tester.widget<UserAvatar>(find.byType(UserAvatar)).image;

    Future<void> choose(WidgetTester tester, String option) async {
      await tester.ensureVisible(find.text('Fotoğrafı değiştir'));
      await tester.tap(find.text('Fotoğrafı değiştir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
    }

    AppUser savedUser() =>
        verify(() => harness.users.updateProfile(captureAny())).captured.single
            as AppUser;

    testWidgets('seçilir, kaydedilir, sonra kaldırılır', (tester) async {
      whenPicked(fromCamera: false).thenAnswer((_) async => photo);
      await openProfile(tester);
      await choose(tester, 'Galeriden seç');
      expect(shown(tester), photo);
      verifyNever(() => harness.users.updateProfile(any()));

      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(savedUser().avatar, photo);
      expect(onSave(tester), isNull);

      // The message covers the save button for a while.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await choose(tester, 'Fotoğrafı kaldır');
      expect(shown(tester), isNull);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(savedUser().avatar, isNull);
    });

    testWidgets('vazgeçmek hata değildir', (tester) async {
      whenPicked(fromCamera: true).thenAnswer((_) async => null);
      await openProfile(tester);
      await choose(tester, 'Fotoğraf çek');
      expect(find.byType(SnackBar), findsNothing);
      expect(onSave(tester), isNull);
    });

    testWidgets('küçültülemeyen fotoğrafta mesaj çıkar', (tester) async {
      whenPicked(fromCamera: false)
          .thenThrow(AppException.rule('Fotoğraf küçültülemedi.'));
      await openProfile(tester);
      await choose(tester, 'Galeriden seç');
      expect(find.text('Fotoğraf küçültülemedi.'), findsOneWidget);
      expect(shown(tester), isNull);
    });

    testWidgets('Android uygulamayı kapattıysa seçim geri gelir', (
      tester,
    ) async {
      when(() => harness.images.recoverLost(maxBytes: 20 * 1024, size: 256))
          .thenAnswer((_) async => photo);
      await openProfile(tester);
      expect(shown(tester), photo);
      expect(onSave(tester), isNotNull);
    });
  });
}
