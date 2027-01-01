import 'package:flutter/material.dart';

import '../core/errors/app_exception.dart';
import '../services/settings_service.dart';

/// Theme choice of the user (NFR-07).
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._settings);

  final SettingsService _settings;

  /// Light until the user chooses (K39).
  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;

  /// Called before the first screen. Keeps the light theme on an error.
  Future<void> load() async {
    try {
      _mode = await _settings.readThemeMode() ?? ThemeMode.light;
      notifyListeners();
    } on AppException {
      // Already written to the debug log.
    }
  }

  Future<void> select(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    try {
      await _settings.saveThemeMode(mode);
    } on AppException {
      // The choice still applies until the app is closed.
    }
  }
}
