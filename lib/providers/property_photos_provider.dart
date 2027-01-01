import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/property_photo.dart';
import '../repositories/photo_repository.dart';
import '../services/connectivity_service.dart';
import '../services/image_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// A chosen photo that is not saved yet.
class PhotoUpload {
  PhotoUpload(this.source);

  /// As it was picked.
  final Uint8List source;

  /// Why it could not be saved. Null while it waits or is sent.
  AppException? error;
}

/// Adds, arranges and deletes the photos of a saved property (FR-PRP-03).
class PropertyPhotosProvider extends ChangeNotifier with SingleOperation {
  PropertyPhotosProvider({
    required this._photos,
    required this._images,
    required this._connectivity,
    required this._changes,
    required this._propertyId,
    required this._mayBeEmpty,
  }) {
    unawaited(reload());
  }

  static const _photoBytes = 200 * 1024;
  static const _photoSize = 1080;
  static const _thumbBytes = 20 * 1024;
  static const _thumbSize = 240;

  final PhotoRepository _photos;
  final ImageService _images;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final String _propertyId;

  /// Only a draft can be without a photo (BR-05).
  final bool _mayBeEmpty;

  ViewState<List<PropertyPhoto>> _state = const ViewLoading();
  ViewState<List<PropertyPhoto>> get state => _state;

  final List<PhotoUpload> _uploads = [];
  List<PhotoUpload> get uploads => List.unmodifiable(_uploads);

  bool _isUploading = false;
  bool _isClosed = false;

  List<PropertyPhoto> get photos => switch (_state) {
    ViewData(:final value) => value,
    _ => const [],
  };

  bool get hasCamera => _images.hasCamera;
  bool get isUploading => _isUploading;
  int get roomLeft => PropertyPhoto.maxCount - photos.length - _uploads.length;
  bool get canRemove => _mayBeEmpty || photos.length > 1;

  Future<void> reload() async {
    _set(const ViewLoading());
    try {
      _set(ViewData(await _photos.all(_propertyId)));
    } on AppException catch (error) {
      _set(ViewError(error));
    }
  }

  /// Sends the picked photos one after another.
  Future<void> pick({required bool fromCamera}) async {
    final picked = await _images.pickMany(
      fromCamera: fromCamera,
      limit: roomLeft,
    );
    _uploads.addAll(picked.take(roomLeft).map(PhotoUpload.new));
    notify();
    await _send();
  }

  Future<void> retry(PhotoUpload upload) {
    upload.error = null;
    notify();
    return _send();
  }

  void discard(PhotoUpload upload) {
    _uploads.remove(upload);
    notify();
  }

  Future<void> makeCover(PropertyPhoto photo) => _arrange([
    photo,
    for (final other in photos)
      if (other.id != photo.id) other,
  ]);

  /// Moves [photo] one place to the front or to the end.
  Future<void> move(PropertyPhoto photo, {required bool forward}) {
    final order = [...photos];
    final from = order.indexWhere((other) => other.id == photo.id);
    final to = forward ? from - 1 : from + 1;
    if (from < 0 || to < 0 || to >= order.length) return Future.value();
    order.insert(to, order.removeAt(from));
    return _arrange(order);
  }

  Future<void> remove(PropertyPhoto photo) => _arrange([
    for (final other in photos)
      if (other.id != photo.id) other,
  ], removed: photo);

  Future<void> _arrange(List<PropertyPhoto> order, {PropertyPhoto? removed}) =>
      runOnce(() async {
        await _connectivity.ensureOnline();
        final isCoverNew =
            order.isNotEmpty && order.first.id != photos.first.id;
        await _photos.arrange(
          _propertyId,
          order,
          removed: removed,
          coverThumb: isCoverNew ? await _thumbOf(order.first.data) : null,
        );
        _state = ViewData(order);
        _changes.report(RecordKind.property);
      });

  Future<void> _send() async {
    if (_isUploading) return;
    _isUploading = true;
    notify();
    while (!_isClosed) {
      final next = _uploads.where((upload) => upload.error == null).firstOrNull;
      if (next == null) break;
      try {
        // Waits for a change of the order that is being saved.
        while (isBusy) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        await runOnce(() => _save(next));
      } on AppException catch (error) {
        next.error = error;
      }
      notify();
    }
    _isUploading = false;
    notify();
  }

  Future<void> _save(PhotoUpload upload) async {
    await _connectivity.ensureOnline();
    final data = await _images.shrink(
      upload.source,
      maxBytes: _photoBytes,
      size: _photoSize,
    );
    final used = {for (final photo in photos) photo.id};
    final photo = PropertyPhoto(
      id: [for (var id = 0; id < PropertyPhoto.maxCount; id++) '$id']
          .firstWhere((id) => !used.contains(id)),
      data: data,
    );
    await _photos.add(
      _propertyId,
      photo,
      others: photos,
      coverThumb: photos.isEmpty ? await _thumbOf(data) : null,
    );
    _state = ViewData([...photos, photo]);
    _uploads.remove(upload);
    _changes.report(RecordKind.property);
  }

  Future<Uint8List> _thumbOf(Uint8List photo) =>
      _images.shrink(photo, maxBytes: _thumbBytes, size: _thumbSize);

  void _set(ViewState<List<PropertyPhoto>> state) {
    _state = state;
    notify();
  }

  @override
  void dispose() {
    _isClosed = true;
    super.dispose();
  }
}
