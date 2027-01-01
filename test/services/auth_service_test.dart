import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/services/auth_service.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockCredential extends Mock implements UserCredential {}

Matcher _fails(AppErrorKind kind) =>
    throwsA(isA<AppException>().having((e) => e.kind, 'kind', kind));

void main() {
  late _MockAuth auth;
  late _MockUser user;
  late AuthService service;

  setUp(() {
    auth = _MockAuth();
    user = _MockUser();
    service = AuthService(auth);
    when(() => user.uid).thenReturn('u1');
    when(() => user.email).thenReturn('ayse@example.com');
    when(() => user.emailVerified).thenReturn(false);
    when(() => user.reload()).thenAnswer((_) async {});
    when(() => user.getIdToken(any())).thenAnswer((_) async => 'token');
    when(() => user.sendEmailVerification()).thenAnswer((_) async {});
    when(() => auth.currentUser).thenReturn(user);
  });

  test('oturum anahtarı verilir, yoksa hata olur', () async {
    when(() => user.getIdToken()).thenAnswer((_) async => 'token');
    expect(await service.idToken(), 'token');
    when(() => user.getIdToken()).thenAnswer((_) async => null);
    await expectLater(service.idToken(), _fails(AppErrorKind.unknown));
  });

  const account = AuthAccount(
    uid: 'u1',
    email: 'ayse@example.com',
    emailVerified: false,
  );

  test('oturum değişiklikleri Firebase tipi olmadan bildirilir', () {
    when(() => auth.userChanges())
        .thenAnswer((_) => Stream.fromIterable([null, user]));
    expect(service.accountChanges, emitsInOrder([null, account]));
  });

  test('kayıt açılan hesabı döner', () async {
    final credential = _MockCredential();
    when(() => credential.user).thenReturn(user);
    when(
      () => auth.createUserWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => credential);

    expect(
      await service.register(email: 'ayse@example.com', password: 'parola12'),
      account,
    );
  });

  test('TS-10: yanlış parola Türkçe hataya çevrilir', () {
    when(
      () => auth.signInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

    expect(
      service.signIn(email: 'ayse@example.com', password: 'yanlis'),
      _fails(AppErrorKind.invalidCredential),
    );
  });

  group('TS-11: parola sıfırlama', () {
    void answer(String? errorCode) {
      final call = when(
        () => auth.sendPasswordResetEmail(email: any(named: 'email')),
      );
      errorCode == null
          ? call.thenAnswer((_) async {})
          : call.thenThrow(FirebaseAuthException(code: errorCode));
    }

    test('kayıtlı ve kayıtsız adres aynı sonucu verir', () async {
      answer(null);
      await expectLater(service.sendPasswordReset('a@example.com'), completes);
      answer('user-not-found');
      await expectLater(service.sendPasswordReset('b@example.com'), completes);
    });

    test('bağlantı hatası ve çok fazla deneme bildirilir', () async {
      answer('network-request-failed');
      await expectLater(
        service.sendPasswordReset('a@example.com'),
        _fails(AppErrorKind.network),
      );
      answer('too-many-requests');
      await expectLater(
        service.sendPasswordReset('a@example.com'),
        _fails(AppErrorKind.tooManyRequests),
      );
    });
  });

  group('e-posta doğrulama', () {
    test('gönderme zamanı saklanır, çıkışta silinir', () async {
      when(() => auth.signOut()).thenAnswer((_) async {});
      expect(service.verificationSentAt, isNull);
      await service.sendVerificationEmail();
      expect(service.verificationSentAt, isNotNull);
      await service.signOut();
      expect(service.verificationSentAt, isNull);
    });

    test('doğrulanmışsa oturum bilgisi zorla yenilenir', () async {
      when(() => user.emailVerified).thenReturn(true);
      expect((await service.refreshAccount()).emailVerified, isTrue);
      verifyInOrder([() => user.reload(), () => user.getIdToken(true)]);
    });

    test('doğrulanmamışsa oturum bilgisi yenilenmez', () async {
      expect((await service.refreshAccount()).emailVerified, isFalse);
      verifyNever(() => user.getIdToken(any()));
    });

    test('oturum kapalıyken istek hata verir, uygulama çökmez', () {
      when(() => auth.currentUser).thenReturn(null);
      expect(service.sendVerificationEmail(), _fails(AppErrorKind.unknown));
    });
  });
}
