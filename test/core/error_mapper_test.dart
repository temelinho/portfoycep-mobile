import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/errors/error_mapper.dart';

void main() {
  // The table in docs/03-technical-architecture.md, section 7.
  const messages = {
    'permission-denied': 'Bu işlem için yetkiniz yok.',
    'unavailable': 'İnternet bağlantısı kurulamadı.',
    'network-request-failed': 'İnternet bağlantısı kurulamadı.',
    'not-found': 'Kayıt bulunamadı veya silinmiş.',
    'resource-exhausted': 'Sistem şu anda yoğun, daha sonra tekrar deneyin.',
    'invalid-credential': 'E-posta veya parola hatalı.',
    'email-already-in-use': 'Bu e-posta ile kayıtlı bir hesap var.',
    'too-many-requests': 'Çok fazla deneme yapıldı, biraz bekleyin.',
    'deadline-exceeded': 'İnternet bağlantısı kurulamadı.',
    'invalid-email': 'Geçerli bir e-posta adresi yazın.',
    'weak-password':
        'Parola en az 8 karakter olmalı, bir harf ve bir rakam içermeli.',
    'password-does-not-meet-requirements':
        'Parola en az 8 karakter olmalı, bir harf ve bir rakam içermeli.',
    'user-disabled': 'Bu hesap kapatılmış.',
    'bilinmeyen-kod': 'Beklenmeyen bir hata oluştu.',
  };

  for (final MapEntry(key: code, value: message) in messages.entries) {
    test('$code doğru mesaja çevrilir', () {
      final result = toAppException(
        FirebaseException(plugin: 'test', code: code, message: 'raw text'),
      );
      expect(result.message, message);
      expect(result.code, code);
    });
  }

  test('Firebase dışındaki hata genel mesaj verir', () {
    final result = toAppException(StateError('raw text'));
    expect(result.kind, AppErrorKind.unknown);
    expect(result.message, isNot(contains('raw text')));
  });

  test('süre aşımı bağlantı hatası sayılır', () {
    expect(toAppException(TimeoutException('')).kind, AppErrorKind.network);
  });

  test('guard Firebase hatasını AppException yapar', () async {
    await expectLater(
      guard<void>(
        () => throw FirebaseException(plugin: 'test', code: 'unavailable'),
      ),
      throwsA(
        isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.network),
      ),
    );
    expect(await guard(() async => 5), 5);
  });

  test('AppException değişmeden döner', () {
    final original = AppException.rule('Bu saatte başka randevunuz var.');
    expect(toAppException(original), same(original));
    expect(original.message, 'Bu saatte başka randevunuz var.');
  });
}
