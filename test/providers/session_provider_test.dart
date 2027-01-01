import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/providers/session_provider.dart';
import 'package:portfoycep/providers/session_state.dart';
import 'package:portfoycep/repositories/user_repository.dart';

import '../support/session_harness.dart';

Matcher _fails(AppErrorKind kind) =>
    throwsA(isA<AppException>().having((e) => e.kind, 'kind', kind));

void main() {
  late SessionHarness harness;
  late SessionProvider session;
  late List<Type> states;

  setUp(() {
    harness = SessionHarness();
    session = harness.session;
    states = [];
    session.addListener(() {
      final state = session.state.runtimeType;
      if (states.isEmpty || states.last != state) states.add(state);
    });
  });

  tearDown(() => session.dispose());

  Future<void> start(AuthAccount? account, [UserDocument? document]) async {
    harness.accounts.add(account);
    await pumpEventQueue();
    if (document != null) harness.emit(document);
    await pumpEventQueue();
  }

  Future<void> register() => session.register(
    accountType: AccountType.agent,
    fullName: 'Ayşe Yılmaz',
    email: 'ayse@example.com',
    phone: '05321234567',
    password: 'parola12',
  );

  group('açılış', () {
    test('hesap yoksa önbellek silinir ve oturumsuz olur (K20)', () async {
      expect(session.state, isA<SessionUnknown>());
      await start(null);
      expect(session.state, isA<SessionSignedOut>());
      verify(() => harness.cache.clear(isInUse: false)).called(1);
    });

    test('hesap ve belge varsa giriş yapılmıştır (FR-AUTH-04)', () async {
      await start(ayse, UserFound(userOf(ayse)));
      final state = session.state as SessionSignedIn;
      expect(state.account, ayse);
      expect(state.user.role, UserRole.customer);
      verifyNever(() => harness.cache.clear(isInUse: any(named: 'isInUse')));
    });

    test('sunucuda belge yoksa kayıt eksiktir', () async {
      await start(ayse, const UserMissing());
      expect(session.state, isA<SessionProfileMissing>());
    });

    test('TS-09: önbellekte bulunamayan belge kaydı eksik saymaz', () async {
      await start(ayse, const UserNotCached());
      final state = session.state as SessionUnreadable;
      expect(state.error.kind, AppErrorKind.network);
      expect(states, isNot(contains(SessionProfileMissing)));

      // The connection comes back.
      harness.emit(UserFound(userOf(ayse)));
      await pumpEventQueue();
      expect(session.state, isA<SessionSignedIn>());
    });

    test('okunamayan belge Tekrar dene ile yeniden okunur', () async {
      await start(ayse);
      harness.emitError(AppException(AppErrorKind.permissionDenied));
      await pumpEventQueue();
      expect(session.state, isA<SessionUnreadable>());

      await session.retry();
      harness.emit(UserFound(userOf(ayse)));
      await pumpEventQueue();
      expect(session.state, isA<SessionSignedIn>());
      verify(() => harness.users.watch('u1')).called(2);
    });
  });

  test('AR-13: rol değişince yeniden giriş gerekmez', () async {
    await start(ayse, UserFound(userOf(ayse)));
    harness.emit(UserFound(userOf(ayse, role: UserRole.agent)));
    await pumpEventQueue();
    expect((session.state as SessionSignedIn).user.role, UserRole.agent);
  });

  group('kayıt', () {
    setUp(() async {
      await start(null);
      states.clear();
    });

    test('TS-07: başarılı kayıt doğrudan ana duruma geçer', () async {
      harness.whenCreate().thenAnswer((_) async {
        // The listener first learns that there is no document yet.
        harness.emit(const UserMissing());
        await pumpEventQueue();
        harness.emit(UserFound(userOf(ayse)));
      });
      await register();

      expect(states, [SessionSignedOut, SessionSignedIn]);
      verify(
        () => harness.users.create(
          account: ayse,
          accountType: AccountType.agent,
          fullName: 'Ayşe Yılmaz',
          phone: '05321234567',
        ),
      ).called(1);
      verify(harness.auth.sendVerificationEmail).called(1);
    });

    test('TS-08: belge yazılamazsa kayıt sonradan tamamlanır', () async {
      harness.whenCreate().thenAnswer((_) async {
        harness.emit(const UserMissing());
        await pumpEventQueue();
        throw AppException(AppErrorKind.network);
      });
      await expectLater(register(), _fails(AppErrorKind.network));
      expect(session.state, isA<SessionProfileMissing>());

      harness.whenCreate().thenAnswer((_) async {
        harness.emit(UserFound(userOf(ayse)));
      });
      await session.completeRegistration(
        accountType: AccountType.agent,
        fullName: 'Ayşe Yılmaz',
        phone: '05321234567',
      );
      expect(session.state, isA<SessionSignedIn>());
      verify(
        () => harness.auth.register(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).called(1);
    });

    test('doğrulama e-postası gönderilemezse kayıt yine geçerlidir', () async {
      when(harness.auth.sendVerificationEmail)
          .thenThrow(AppException(AppErrorKind.tooManyRequests));
      await register();
      expect(session.state, isA<SessionSignedIn>());
    });

    test('e-posta kayıtlıysa oturumsuz kalır', () async {
      when(
        () => harness.auth.register(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(AppException(AppErrorKind.emailInUse));
      await expectLater(register(), _fails(AppErrorKind.emailInUse));
      expect(session.state, isA<SessionSignedOut>());
      expect(session.isBusy, isFalse);
    });

    test('AR-20: internet yoksa hesap açılmaz', () async {
      when(harness.connectivity.ensureOnline)
          .thenThrow(AppException(AppErrorKind.network));
      await expectLater(register(), _fails(AppErrorKind.network));
      verifyNever(
        () => harness.auth.register(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });

    test('TS-16: art arda iki çağrı tek istek gönderir', () async {
      await Future.wait([register(), register()]);
      verify(
        () => harness.auth.register(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).called(1);
    });
  });

  group('çıkış', () {
    test('TS-15: belge bırakılır, oturum kapanır, önbellek silinir', () async {
      await start(ayse, UserFound(userOf(ayse)));
      when(harness.auth.signOut).thenAnswer((_) async {
        expect(harness.isDocumentWatched, isFalse);
        harness.accounts.add(null);
      });

      await session.signOut();
      await pumpEventQueue();

      verifyInOrder([
        harness.auth.signOut,
        () => harness.cache.clear(isInUse: true),
      ]);
      expect(states, [
        SessionUnknown,
        SessionSignedIn,
        SessionUnknown,
        SessionSignedOut,
      ]);
    });

    test('TS-15: yeni oturum, önbellek silinmeden başlamaz', () async {
      await start(ayse, UserFound(userOf(ayse)));
      final cleared = Completer<void>();
      when(() => harness.cache.clear(isInUse: true))
          .thenAnswer((_) => cleared.future);

      final signOut = session.signOut();
      await pumpEventQueue();
      const other = AuthAccount(
        uid: 'u2',
        email: 'ali@example.com',
        emailVerified: true,
      );
      harness.accounts.add(other);
      await pumpEventQueue();
      verifyNever(() => harness.users.watch('u2'));

      cleared.complete();
      await signOut;
      await pumpEventQueue();
      verify(() => harness.users.watch('u2')).called(1);
      harness.emit(UserFound(userOf(other)));
      await pumpEventQueue();
      expect((session.state as SessionSignedIn).user.id, 'u2');
    });

    test('önbellek silinemezse çıkış yine tamamlanır', () async {
      await start(ayse, UserFound(userOf(ayse)));
      when(() => harness.cache.clear(isInUse: true))
          .thenThrow(AppException(AppErrorKind.unknown));
      await session.signOut();
      expect(session.state, isA<SessionSignedOut>());
    });

    test('oturum sonlandırılamazsa kullanıcı içeride kalır', () async {
      await start(ayse, UserFound(userOf(ayse)));
      when(harness.auth.signOut).thenThrow(AppException(AppErrorKind.unknown));
      await expectLater(session.signOut(), _fails(AppErrorKind.unknown));
      harness.emit(UserFound(userOf(ayse)));
      await pumpEventQueue();
      expect(session.state, isA<SessionSignedIn>());
    });

    test('başka yerde kapanan oturumda da temizlik yapılır', () async {
      await start(ayse, UserFound(userOf(ayse)));
      await start(null);
      expect(session.state, isA<SessionSignedOut>());
      verify(() => harness.cache.clear(isInUse: true)).called(1);
    });
  });
}
