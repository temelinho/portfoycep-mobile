import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

import '../core/errors/app_exception.dart';

/// Returns [image] as a JPEG whose shorter side is about [size] pixels.
typedef ImageCompressor = Future<Uint8List> Function(
  Uint8List image, {
  required int size,
  required int quality,
});

/// Picks a photo and shrinks it until it fits in a document (AR-25).
class ImageService {
  ImageService(this._picker, {this._compress = _compressToJpeg});

  /// Keeps large camera photos from filling the memory while shrinking.
  static const _maxPickedSide = 1600.0;
  static const _qualities = [85, 70, 55, 40];
  static const _smallestSize = 64;

  final ImagePicker _picker;
  final ImageCompressor _compress;

  /// In a browser the camera option would open the same file window.
  bool get hasCamera => !kIsWeb;

  /// Returns null when the user picks nothing.
  Future<Uint8List?> pick({
    required bool fromCamera,
    required int maxBytes,
    required int size,
  }) async {
    final photo = await _read(
      () => _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: _maxPickedSide,
        maxHeight: _maxPickedSide,
      ),
    );
    return photo == null ? null : shrink(photo, maxBytes: maxBytes, size: size);
  }

  /// Returns at most [limit] photos as they are, or none.
  Future<List<Uint8List>> pickMany({
    required bool fromCamera,
    required int limit,
  }) async {
    if (limit < 1) return const [];
    try {
      final files = fromCamera || limit == 1
          ? [
              ?await _picker.pickImage(
                source: fromCamera ? ImageSource.camera : ImageSource.gallery,
                maxWidth: _maxPickedSide,
                maxHeight: _maxPickedSide,
              ),
            ]
          : await _picker.pickMultiImage(
              limit: limit,
              maxWidth: _maxPickedSide,
              maxHeight: _maxPickedSide,
            );
      return [for (final file in files.take(limit)) await file.readAsBytes()];
    } catch (error) {
      debugPrint('Fotoğraf alınamadı: ${error.runtimeType}');
      throw AppException.rule('Fotoğraf alınamadı, tekrar deneyin.');
    }
  }

  /// The photo that was picked while Android closed the app, if any.
  Future<Uint8List?> recoverLost({
    required int maxBytes,
    required int size,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    final photo = await _read(
      () async => (await _picker.retrieveLostData()).file,
    );
    return photo == null ? null : shrink(photo, maxBytes: maxBytes, size: size);
  }

  /// Lowers the quality first and the size after that.
  Future<Uint8List> shrink(
    Uint8List photo, {
    required int maxBytes,
    required int size,
  }) async {
    try {
      for (var side = size; side >= _smallestSize; side = side * 3 ~/ 4) {
        for (final quality in _qualities) {
          final result = await _compress(photo, size: side, quality: quality);
          if (result.isNotEmpty && result.length <= maxBytes) return result;
        }
      }
    } catch (error) {
      // The file is not a picture or its format is not supported.
      debugPrint('Fotoğraf küçültülemedi: ${error.runtimeType}');
    }
    throw AppException.rule(
      'Fotoğraf küçültülemedi, başka bir fotoğraf seçin.',
    );
  }

  Future<Uint8List?> _read(Future<XFile?> Function() pick) async {
    try {
      return await (await pick())?.readAsBytes();
    } catch (error) {
      debugPrint('Fotoğraf alınamadı: ${error.runtimeType}');
      throw AppException.rule('Fotoğraf alınamadı, tekrar deneyin.');
    }
  }

  /// Leaves out the EXIF data, which can hold the location.
  static Future<Uint8List> _compressToJpeg(
    Uint8List image, {
    required int size,
    required int quality,
  }) => FlutterImageCompress.compressWithList(
    image,
    minWidth: size,
    minHeight: size,
    quality: quality,
  );
}
