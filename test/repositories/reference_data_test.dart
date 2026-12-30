import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/permission.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/location_repository.dart';
import 'package:portfoycep/repositories/role_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  Matcher throwsKind(AppErrorKind kind) =>
      throwsA(isA<AppException>().having((e) => e.kind, 'kind', kind));

  group('RoleRepository', () {
    test('izinleri okur, bilmediğini atlar', () async {
      await firestore.doc('roles/customer').set({
        'name': 'Müşteri',
        'permissions': ['office.create', 'moon.visit'],
      });
      expect(await RoleRepository(firestore).permissionsOf(UserRole.customer), {
        Permission.officeCreate,
      });
    });

    test('belge yoksa hata verir', () async {
      await expectLater(
        RoleRepository(firestore).permissionsOf(UserRole.agent),
        throwsKind(AppErrorKind.unknown),
      );
    });
  });

  group('LocationRepository', () {
    Future<void> add(String id, String name) =>
        firestore.doc('locations/$id').set({
          'name': name,
          'districts': [
            {'id': '$id-merkez', 'name': 'Merkez'},
          ],
        });

    test('illeri Türkçe sırayla ve bir kez okur', () async {
      await add('20', 'Denizli');
      await add('76', 'Iğdır');
      await add('19', 'Çorum');
      await add('34', 'İstanbul');
      final repository = LocationRepository(firestore);
      final cities = await repository.cities();
      expect(
        [for (final city in cities) city.name],
        ['Çorum', 'Denizli', 'Iğdır', 'İstanbul'],
      );
      expect(cities.first.districts.single.id, '19-merkez');
      expect(await repository.cities(), same(cities));
    });

    test('boş liste bağlantı hatasıdır ve saklanmaz', () async {
      final repository = LocationRepository(firestore);
      await expectLater(repository.cities(), throwsKind(AppErrorKind.network));
      await add('44', 'Malatya');
      expect(await repository.cities(), hasLength(1));
    });
  });
}
