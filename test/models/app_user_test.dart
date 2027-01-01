import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/app_user.dart';
import 'package:portfoycep/models/user_role.dart';

Map<String, dynamic> _document([Map<String, dynamic> changes = const {}]) => {
  'fullName': 'Ayşe Yılmaz',
  'email': 'ayse@example.com',
  'phone': '05321234567',
  'role': 'customer',
  'officeId': null,
  'invitationId': null,
  'ownerIds': <dynamic>[],
  'avatar': null,
  ...changes,
};

void main() {
  test('kayıttaki müşteri belgesi okunur', () {
    final user = AppUser.fromMap('u1', _document());

    expect(user.id, 'u1');
    expect(user.fullName, 'Ayşe Yılmaz');
    expect(user.email, 'ayse@example.com');
    expect(user.phone, '05321234567');
    expect(user.role, UserRole.customer);
    expect(user.officeId, isNull);
    expect(user.ownerIds, isEmpty);
    expect(user.avatar, isNull);
  });

  test('hesap türü okunur, eski belgede rolden anlaşılır (K35)', () {
    AccountType typeOf(Map<String, dynamic> changes) =>
        AppUser.fromMap('u1', _document(changes)).accountType;
    expect(typeOf({'accountType': 'agent'}), AccountType.agent);
    expect(typeOf({'accountType': 'office_owner'}), AccountType.officeOwner);
    expect(typeOf({}), AccountType.customer);
    expect(typeOf({'role': 'property_owner'}), AccountType.customer);
    expect(typeOf({'role': 'office_owner'}), AccountType.officeOwner);
    expect(
      () => typeOf({'accountType': 'admin'}),
      throwsA(isA<AppException>()),
    );
  });

  test('BR-03: her tür yalnızca kendi davetini kabul edebilir', () {
    expect(
      {
        for (final type in AccountType.values)
          type: UserRole.values.where(type.canBecome).toSet(),
      },
      {
        AccountType.officeOwner: {UserRole.officeOwner},
        AccountType.agent: {UserRole.agent},
        AccountType.customer: {UserRole.propertyOwner, UserRole.customer},
      },
    );
  });

  test('dolu alanlar okunur', () {
    final user = AppUser.fromMap(
      'u1',
      _document({
        'role': 'agent',
        'officeId': 'o1',
        'ownerIds': <dynamic>['w1', 'w2'],
        'avatar': Blob(Uint8List.fromList([1, 2, 3])),
      }),
    );

    expect(user.role, UserRole.agent);
    expect(user.officeId, 'o1');
    expect(user.ownerIds, ['w1', 'w2']);
    expect(user.avatar, [1, 2, 3]);
  });

  test('her rol 04 dokümanındaki değerle eşleşir', () {
    const ids = {
      'office_owner': UserRole.officeOwner,
      'agent': UserRole.agent,
      'property_owner': UserRole.propertyOwner,
      'customer': UserRole.customer,
    };
    expect(ids, hasLength(UserRole.values.length));
    ids.forEach((id, role) => expect(UserRole.tryParse(id), role));
  });

  group('bozuk belge müşteri sayılmaz, hata verir:', () {
    final broken = <String, Map<String, dynamic>>{
      'bilinmeyen rol': _document({'role': 'admin'}),
      'rol yok': _document()..remove('role'),
      'ad yok': _document()..remove('fullName'),
      'telefon yok': _document()..remove('phone'),
      'e-posta yanlış tipte': _document({'email': 5}),
      'mal sahibi listesi yanlış tipte': _document({
        'ownerIds': <dynamic>['w1', 5],
      }),
      'ofis yanlış tipte': _document({'officeId': 5}),
      'fotoğraf yanlış tipte': _document({'avatar': 'metin'}),
    };
    broken.forEach((name, data) {
      test(name, () {
        expect(() => AppUser.fromMap('u1', data), throwsA(isA<AppException>()));
      });
    });
  });

  test('copyWith yalnızca verilen alanı değiştirir', () {
    final user = AppUser.fromMap(
      'u1',
      _document({
        'avatar': Blob(Uint8List.fromList([1])),
      }),
    );

    final renamed = user.copyWith(fullName: 'Ayşe Demir');
    expect(renamed.fullName, 'Ayşe Demir');
    expect(renamed.phone, user.phone);
    expect(renamed.avatar, user.avatar);
    expect(user.copyWith(avatar: () => null).avatar, isNull);
  });

  test('aynı içerik eşit, farklı içerik farklıdır', () {
    AppUser read([Map<String, dynamic> changes = const {}]) => AppUser.fromMap(
      'u1',
      _document({
        'avatar': Blob(Uint8List.fromList([1, 2])),
        ...changes,
      }),
    );

    expect(read(), read());
    expect(read().hashCode, read().hashCode);
    expect(read(), isNot(read({'role': 'agent'})));
    expect(
      read(),
      isNot(
        read({
          'avatar': Blob(Uint8List.fromList([1, 3])),
        }),
      ),
    );
  });
}
