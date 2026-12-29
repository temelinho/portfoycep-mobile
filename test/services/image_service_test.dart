import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/services/image_service.dart';

class _MockPicker extends Mock implements ImagePicker {}

void main() {
  late _MockPicker picker;
  late List<(int, int)> attempts;
  final photo = Uint8List(5000);

  setUpAll(() => registerFallbackValue(ImageSource.gallery));
  setUp(() {
    picker = _MockPicker();
    attempts = [];
  });

  /// Shrinks to [bytes] of the tried size and quality.
  ImageService create(int Function(int size, int quality) bytes) =>
      ImageService(
        picker,
        compress: (image, {required size, required quality}) async {
          attempts.add((size, quality));
          return Uint8List(bytes(size, quality));
        },
      );

  When<Future<XFile?>> whenPicked() => when(
    () => picker.pickImage(
      source: any(named: 'source'),
      maxWidth: any(named: 'maxWidth'),
      maxHeight: any(named: 'maxHeight'),
    ),
  );

  Matcher throwsRule(String message) =>
      throwsA(isA<AppException>().having((e) => e.message, 'message', message));

  test('sığan ilk sonuç kullanılır', () async {
    final service = create((_, _) => 1000);
    final result = await service.shrink(photo, maxBytes: 1000, size: 256);
    expect(result, hasLength(1000));
    expect(attempts, [(256, 85)]);
  });

  test('önce kalite, sonra boyut düşürülür', () async {
    final service = create((size, quality) => size * quality);
    final result = await service.shrink(photo, maxBytes: 8000, size: 256);
    expect(result.length, lessThanOrEqualTo(8000));
    expect(attempts, [
      (256, 85),
      (256, 70),
      (256, 55),
      (256, 40),
      (192, 85),
      (192, 70),
      (192, 55),
      (192, 40),
    ]);
  });

  test('sınıra inemezse veya dosya resim değilse hata verir', () async {
    const message = 'Fotoğraf küçültülemedi, başka bir fotoğraf seçin.';
    await expectLater(
      create((_, _) => 1001).shrink(photo, maxBytes: 1000, size: 256),
      throwsRule(message),
    );
    await expectLater(
      create((_, _) => throw StateError('bozuk'))
          .shrink(photo, maxBytes: 1000, size: 256),
      throwsRule(message),
    );
  });

  test('vazgeçilirse null döner, küçültme çalışmaz', () async {
    whenPicked().thenAnswer((_) async => null);
    final result = await create((_, _) => 1)
        .pick(fromCamera: true, maxBytes: 1000, size: 256);
    expect(result, isNull);
    expect(attempts, isEmpty);
  });

  test('seçilen fotoğraf küçültülür', () async {
    whenPicked().thenAnswer((_) async => XFile.fromData(photo));
    final result = await create((_, _) => 10)
        .pick(fromCamera: false, maxBytes: 1000, size: 256);
    expect(result, hasLength(10));
  });

  test('kamera açılamazsa Türkçe hata verir', () async {
    whenPicked().thenThrow(PlatformException(code: 'camera_access_denied'));
    await expectLater(
      create((_, _) => 1).pick(fromCamera: true, maxBytes: 1000, size: 256),
      throwsRule('Fotoğraf alınamadı, tekrar deneyin.'),
    );
  });

  test('Android kapattıysa kaybolan seçim alınır', () async {
    when(picker.retrieveLostData)
        .thenAnswer((_) async => LostDataResponse(file: XFile.fromData(photo)));
    final result = await create((_, _) => 10)
        .recoverLost(maxBytes: 1000, size: 256);
    expect(result, hasLength(10));
  });
}
