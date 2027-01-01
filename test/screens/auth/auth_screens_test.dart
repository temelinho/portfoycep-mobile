import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/theme/app_theme.dart';
import 'package:portfoycep/repositories/user_repository.dart';

import '../../support/app_tester.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;

  setUp(() => harness = SessionHarness());

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder button(String label) => find.widgetWithText(FilledButton, label);
  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextFormField>(field(label)).controller!.text;

  Future<void> signedOut(WidgetTester tester) async {
    harness.accounts.add(null);
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  void whenSignIn(Future<void> Function() answer) => when(
    () => harness.auth.signIn(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) => answer());

  group('giriş', () {
    testWidgets('TS-12: oturumsuz /home giriş ekranını açar', (tester) async {
      await pumpRoutedApp(tester, harness, initialLocation: AppRoutes.home);
      await signedOut(tester);
      expect(button('Giriş yap'), findsOneWidget);
    });

    testWidgets('en küçük telefonda iki alan da kaydırmadan görünür', (
      tester,
    ) async {
      await pumpRoutedApp(tester, harness, textScale: 1);
      await signedOut(tester);
      final buttonTop = tester.getTopLeft(button('Giriş yap')).dy;
      expect(tester.getCenter(field('Parola')).dy, lessThan(buttonTop));
    });

    testWidgets('boş form sunucuya gönderilmez', (tester) async {
      await pumpRoutedApp(tester, harness);
      await signedOut(tester);
      await tester.tap(button('Giriş yap'));
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir e-posta adresi yazın.'), findsOneWidget);
      expect(find.text('Parolanızı yazın.'), findsOneWidget);
      verifyNever(harness.connectivity.ensureOnline);
    });

    testWidgets('TS-10: yanlış parolada form korunur', (tester) async {
      whenSignIn(
        () async => throw AppException(AppErrorKind.invalidCredential),
      );
      await pumpRoutedApp(tester, harness);
      await signedOut(tester);
      await tester.enterText(field('E-posta'), ' ayse@example.com ');
      await tester.enterText(field('Parola'), 'kısa');
      await tester.tap(button('Giriş yap'));
      await tester.pumpAndSettle();

      expect(find.text('E-posta veya parola hatalı.'), findsOneWidget);
      expect(textOf(tester, 'E-posta'), ' ayse@example.com ');
      expect(textOf(tester, 'Parola'), 'kısa');
      verify(
        () => harness.auth.signIn(email: 'ayse@example.com', password: 'kısa'),
      ).called(1);
    });

    testWidgets('TS-16: işlem sürerken düğme kapalıdır', (tester) async {
      final answer = Completer<void>();
      whenSignIn(() => answer.future);
      await pumpRoutedApp(tester, harness);
      await signedOut(tester);
      await tester.enterText(field('E-posta'), 'ayse@example.com');
      await tester.enterText(field('Parola'), 'parola12');
      // Twice before the screen is drawn again.
      await tester.tap(button('Giriş yap'));
      await tester.tap(button('Giriş yap'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      verify(
        () => harness.auth.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).called(1);
      answer.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('TS-43: hesap türleri giriş ekranında yazar', (tester) async {
      await pumpRoutedApp(tester, harness);
      await signedOut(tester);
      expect(
        find.textContaining('Ofis yöneticisi, emlak danışmanı ve müşteriler'),
        findsOneWidget,
      );
    });

    testWidgets('başarılı giriş ana sayfayı açar', (tester) async {
      final router = await pumpRoutedApp(tester, harness);
      await signedOut(tester);
      await tester.enterText(field('E-posta'), 'ayse@example.com');
      await tester.enterText(field('Parola'), 'parola12');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      harness.emit(UserFound(userOf(ayse)));
      await tester.pumpAndSettle();

      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
      router.go(AppRoutes.login);
      await tester.pumpAndSettle();
      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    });
  });

  group('kayıt', () {
    Future<void> openForm(WidgetTester tester) async {
      await pumpRoutedApp(tester, harness);
      await signedOut(tester);
      await tapVisible(tester, find.text('Hesap oluştur'));
      await tester.pumpAndSettle();
    }

    Future<void> fillForm(WidgetTester tester) async {
      await tapVisible(tester, find.text('Emlak danışmanı'));
      await tester.enterText(field('Ad soyad'), 'Ayşe Yılmaz');
      await tester.enterText(field('E-posta'), 'ayse@example.com');
      await tester.enterText(field('Telefon'), '05321234567');
      await tester.enterText(field('Parola'), 'parola12');
      await tapVisible(tester, find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
    }

    testWidgets('boş formda her alan nasıl düzeltileceğini söyler', (
      tester,
    ) async {
      await openForm(tester);
      await tester.tap(button('Hesap oluştur'));
      await tester.pumpAndSettle();
      for (final message in [
        'Hesap türünü seçin.',
        'Ad soyad en az 3 karakter olmalı.',
        'Geçerli bir e-posta adresi yazın.',
        'Telefon 05 ile başlamalı ve 11 haneli olmalı.',
        'Parola en az 8 karakter olmalı.',
        'Devam etmek için onaylayın.',
      ]) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
      verifyNever(harness.connectivity.ensureOnline);
    });

    testWidgets('bilgilendirme metni açılır ve kapanır', (tester) async {
      await openForm(tester);
      await tapVisible(tester, find.text('Bilgilendirme metnini oku'));
      await tester.pumpAndSettle();
      expect(find.textContaining('üniversite ders projesidir'), findsOneWidget);
      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
      expect(find.textContaining('üniversite ders projesidir'), findsNothing);
    });

    testWidgets('TS-43: üç hesap türü açıklanır, hiçbiri seçili gelmez', (
      tester,
    ) async {
      await openForm(tester);
      for (final type in AccountType.values) {
        expect(find.text(type.label), findsOneWidget);
      }
      expect(find.text('Bu seçim sonradan değiştirilemez.'), findsOneWidget);
      final group = tester.widget<RadioGroup<AccountType>>(
        find.byType(RadioGroup<AccountType>),
      );
      expect(group.groupValue, isNull);
    });

    testWidgets('TS-07: kayıt ana sayfayı açar (AC-01)', (tester) async {
      await openForm(tester);
      await fillForm(tester);
      expect(textOf(tester, 'Telefon'), '0532 123 45 67');
      await tester.tap(button('Hesap oluştur'));
      await tester.pumpAndSettle();

      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
      verify(
        () => harness.users.create(
          account: ayse,
          accountType: AccountType.agent,
          fullName: 'Ayşe Yılmaz',
          phone: '05321234567',
        ),
      ).called(1);
    });

    testWidgets('TS-08: belge yazılamazsa tamamlama hâli açılır', (
      tester,
    ) async {
      harness.whenCreate().thenAnswer((_) async {
        harness.emit(const UserMissing());
        throw AppException(AppErrorKind.network);
      });
      await openForm(tester);
      await fillForm(tester);
      await tester.tap(button('Hesap oluştur'));
      await tester.pumpAndSettle();

      expect(find.text('Kaydınızı tamamlayın'), findsOneWidget);
      expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
      expect(field('Parola'), findsNothing);
      expect(textOf(tester, 'Ad soyad'), 'Ayşe Yılmaz');
      expect(textOf(tester, 'Telefon'), '0532 123 45 67');

      harness.whenCreate().thenAnswer((_) async {
        harness.emit(UserFound(userOf(ayse)));
      });
      await tester.tap(button('Kaydı tamamla'));
      await tester.pumpAndSettle();
      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    });

    testWidgets('kayıtlı e-postada form silinmez', (tester) async {
      when(
        () => harness.auth.register(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(AppException(AppErrorKind.emailInUse));
      await openForm(tester);
      await fillForm(tester);
      await tester.tap(button('Hesap oluştur'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bu e-posta ile kayıtlı bir hesap var.'),
        findsOneWidget,
      );
      expect(textOf(tester, 'Ad soyad'), 'Ayşe Yılmaz');
    });

    testWidgets('geri tuşu giriş ekranına döner', (tester) async {
      await openForm(tester);
      expect(field('Ad soyad'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(button('Giriş yap'), findsOneWidget);
    });
  });

  testWidgets('TS-11: parola sıfırlama sonucu adresi ele vermez', (
    tester,
  ) async {
    await pumpRoutedApp(tester, harness);
    await signedOut(tester);
    await tapVisible(tester, find.text('Parolamı unuttum'));
    await tester.pumpAndSettle();
    await tester.enterText(field('E-posta'), 'yok@example.com');
    await tester.tap(button('Bağlantı gönder'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bu adrese kayıtlı bir hesap varsa bağlantı gönderdik.'),
      findsOneWidget,
    );
    await tester.tap(button('Girişe dön'));
    await tester.pumpAndSettle();
    expect(button('Giriş yap'), findsOneWidget);
  });

  group('oturum', () {
    testWidgets('TS-14: çıkıştan sonra geri tuşu korumalı ekranı açmaz', (
      tester,
    ) async {
      final router = await pumpSignedIn(tester, harness);
      router
        ..go(AppRoutes.profile)
        ..push<void>(AppRoutes.settings).ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Çıkış yap'));
      await tester.pumpAndSettle();
      await tester.tap(button('Çıkış yap'));
      await tester.pumpAndSettle();
      expect(button('Giriş yap'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Merhaba, Ayşe'), findsNothing);
    });

    testWidgets('çıkıştan vazgeçilebilir', (tester) async {
      final router = await pumpSignedIn(tester, harness);
      router
        ..go(AppRoutes.profile)
        ..push<void>(AppRoutes.settings).ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Çıkış yap'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.text('Ayarlar'), findsOneWidget);
      verifyNever(harness.auth.signOut);
    });

    testWidgets('TS-13: yetkisiz sayfa uyarısı bir kez gösterilir', (
      tester,
    ) async {
      final router = await pumpSignedIn(tester, harness);

      router.go('${AppRoutes.home}?${AppRoutes.accessDenied}');
      await tester.pumpAndSettle();
      expect(find.text('Bu sayfaya erişiminiz yok.'), findsOneWidget);
      expect(router.state.uri.toString(), AppRoutes.home);
    });

    testWidgets('TS-09: okunamayan hesapta hata ve iki düğme çıkar', (
      tester,
    ) async {
      await pumpRoutedApp(tester, harness);
      harness.accounts.add(ayse);
      await tester.pumpAndSettle();
      harness.emit(const UserNotCached());
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Hesap bilgileriniz okunamadı. İnternet bağlantısı kurulamadı.',
        ),
        findsOneWidget,
      );
      expect(find.text('Çıkış yap'), findsOneWidget);

      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      harness.emit(UserFound(userOf(ayse)));
      await tester.pumpAndSettle();
      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    });

    testWidgets('bilinmeyen adres uyarı gösterir ve geri döndürür', (
      tester,
    ) async {
      final router = await pumpSignedIn(tester, harness);
      router.go('/yok');
      await tester.pumpAndSettle();
      expect(find.text('Bu sayfa bulunamadı.'), findsOneWidget);
      await tester.tap(find.text('Ana sayfaya dön'));
      await tester.pumpAndSettle();
      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    });
  });

  testWidgets('TS-17: yatay ve geniş ekranda, koyu temada taşma olmaz', (
    tester,
  ) async {
    for (final size in const [Size(640, 360), Size(1000, 700)]) {
      final harness = SessionHarness();
      final router = await pumpRoutedApp(
        tester,
        harness,
        size: size,
        theme: AppTheme.dark,
      );
      harness.accounts.add(null);
      await tester.pumpAndSettle();
      for (final path in [AppRoutes.register, AppRoutes.forgotPassword]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(FilledButton)).width,
          lessThanOrEqualTo(600),
        );
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
