import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/errors/error_mapper.dart';

/// Preferences that stay on the device. They hold no personal data and are
/// kept after sign-out.
class SettingsService {
  SettingsService(this._preferences);

  static const _themeModeKey = 'theme_mode';

  final SharedPreferencesAsync _preferences;

  /// Null when nothing was chosen yet.
  Future<ThemeMode?> readThemeMode() => guard(
    () async => ThemeMode.values
        .asNameMap()[await _preferences.getString(_themeModeKey)],
  );

  Future<void> saveThemeMode(ThemeMode mode) =>
      guard(() => _preferences.setString(_themeModeKey, mode.name));
}
