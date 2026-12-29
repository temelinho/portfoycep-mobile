import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import '../services/connectivity_service.dart';
import '../services/image_service.dart';

/// Saves the profile of the signed-in user (FR-AUTH-08). The session reads
/// the new values from the user document.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    required this._connectivity,
    required this._images,
    required this._users,
  });

  /// Same limit as in the security rules (AU-09).
  static const _maxPhotoBytes = 20 * 1024;
  static const _photoSize = 256;

  final ConnectivityService _connectivity;
  final ImageService _images;
  final UserRepository _users;

  Future<void>? _saving;
  bool _isDisposed = false;

  bool get isBusy => _saving != null;

  bool _isPicking = false;
  bool get isPicking => _isPicking;

  bool get hasCamera => _images.hasCamera;

  /// Returns null when the user picks nothing.
  Future<Uint8List?> pickPhoto({required bool fromCamera}) => _pick(
    () => _images.pick(
      fromCamera: fromCamera,
      maxBytes: _maxPhotoBytes,
      size: _photoSize,
    ),
  );

  Future<Uint8List?> recoverLostPhoto() => _pick(
    () => _images.recoverLost(maxBytes: _maxPhotoBytes, size: _photoSize),
  );

  Future<Uint8List?> _pick(Future<Uint8List?> Function() pick) async {
    if (_isPicking) return null;
    _isPicking = true;
    notifyListeners();
    try {
      return await pick();
    } finally {
      _isPicking = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// A second call while saving gets the running one (AR-09).
  Future<void> save(AppUser user) {
    if (_saving case final running?) return running;
    final saving = _save(user).whenComplete(() {
      _saving = null;
      if (!_isDisposed) notifyListeners();
    });
    _saving = saving;
    notifyListeners();
    return saving;
  }

  Future<void> _save(AppUser user) async {
    await _connectivity.ensureOnline();
    await _users.updateProfile(user);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
