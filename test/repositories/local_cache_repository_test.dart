import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/repositories/local_cache_repository.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

void main() {
  late _MockFirestore firestore;

  setUp(() {
    firestore = _MockFirestore();
    when(firestore.terminate).thenAnswer((_) async {});
    when(firestore.clearPersistence).thenAnswer((_) async {});
  });

  test('kullanılmış Firestore önce kapatılır, sonra silinir', () async {
    await LocalCacheRepository(
      firestore,
      isStoredOnDisk: true,
    ).clear(isInUse: true);
    verifyInOrder([firestore.terminate, firestore.clearPersistence]);
  });

  test('açılışta yalnızca silinir', () async {
    await LocalCacheRepository(
      firestore,
      isStoredOnDisk: true,
    ).clear(isInUse: false);
    verifyNever(firestore.terminate);
    verify(firestore.clearPersistence).called(1);
  });

  test("web'de hiçbiri çağrılmaz", () async {
    await LocalCacheRepository(
      firestore,
      isStoredOnDisk: false,
    ).clear(isInUse: true);
    verifyZeroInteractions(firestore);
  });

  test('silinemezse AppException verir', () {
    when(
      firestore.clearPersistence,
    ).thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'internal'));
    expect(
      LocalCacheRepository(
        firestore,
        isStoredOnDisk: true,
      ).clear(isInUse: false),
      throwsA(isA<AppException>()),
    );
  });
}
