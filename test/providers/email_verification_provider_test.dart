import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/providers/email_verification_provider.dart';

import '../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  DateTime? sentAt;

  setUp(() {
    harness = SessionHarness();
    sentAt = null;
    when(() => harness.auth.verificationSentAt).thenAnswer((_) => sentAt);
  });

  /// Uses the test clock, which moves only with `tester.pump`.
  EmailVerificationProvider create(WidgetTester tester) {
    DateTime now() => tester.binding.clock.now();
    when(harness.auth.sendVerificationEmail)
        .thenAnswer((_) async => sentAt = now());
    return EmailVerificationProvider(
      auth: harness.auth,
      connectivity: harness.connectivity,
      now: now,
    );
  }

  testWidgets('60 saniye dolmadan yeniden gönderilmez', (tester) async {
    final provider = create(tester);
    expect(await provider.resend(), isTrue);
    expect(provider.secondsLeft, 60);

    await tester.pump(const Duration(seconds: 59));
    expect(provider.secondsLeft, 1);
    expect(await provider.resend(), isFalse);
    verify(harness.auth.sendVerificationEmail).called(1);

    await tester.pump(const Duration(seconds: 1));
    expect(provider.secondsLeft, 0);
    expect(await provider.resend(), isTrue);
    verify(harness.auth.sendVerificationEmail).called(1);
    provider.dispose();
  });

  testWidgets('kayıtta gönderilen ilk e-posta da sayılır', (tester) async {
    final provider = create(tester);
    sentAt = tester.binding.clock.now().subtract(const Duration(seconds: 20));
    provider.syncWait();
    expect(provider.secondsLeft, 40);

    // Sign-out: the next account does not wait for the previous one.
    sentAt = null;
    provider.syncWait();
    expect(provider.secondsLeft, 0);
    provider.dispose();
  });

  test('gönderilemezse bekleme başlamaz', () async {
    when(harness.auth.sendVerificationEmail)
        .thenThrow(AppException(AppErrorKind.tooManyRequests));
    final provider = EmailVerificationProvider(
      auth: harness.auth,
      connectivity: harness.connectivity,
    );
    addTearDown(provider.dispose);
    await expectLater(provider.resend(), throwsA(isA<AppException>()));
    expect(provider.secondsLeft, 0);
    expect(provider.isBusy, isFalse);
  });

  test('doğrulama durumu sunucudan yenilenir', () async {
    when(harness.auth.refreshAccount).thenAnswer(
      (_) async =>
          AuthAccount(uid: ayse.uid, email: ayse.email, emailVerified: true),
    );
    final provider = EmailVerificationProvider(
      auth: harness.auth,
      connectivity: harness.connectivity,
    );
    addTearDown(provider.dispose);
    expect(await provider.check(), isTrue);
  });
}
