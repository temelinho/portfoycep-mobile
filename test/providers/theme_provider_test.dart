import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/providers/theme_provider.dart';
import 'package:portfoycep/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPreferences extends Mock implements SharedPreferencesAsync {}

void main() {
  late _MockPreferences preferences;
  late ThemeProvider themes;

  setUp(() {
    preferences = _MockPreferences();
    when(() => preferences.setString(any(), any())).thenAnswer((_) async {});
    themes = ThemeProvider(SettingsService(preferences));
  });

  void whenSaved(String? value) =>
      when(() => preferences.getString('theme_mode'))
          .thenAnswer((_) async => value);

  test('kayıtlı tema açılışta okunur', () async {
    whenSaved('dark');
    await themes.load();
    expect(themes.mode, ThemeMode.dark);
  });

  test('kayıt yoksa, bilinmiyorsa veya okunamazsa açık tema (K39)', () async {
    whenSaved(null);
    await themes.load();
    expect(themes.mode, ThemeMode.light);
    whenSaved('mor');
    await themes.load();
    expect(themes.mode, ThemeMode.light);
    when(() => preferences.getString(any())).thenThrow(StateError('okunamadı'));
    await themes.load();
    expect(themes.mode, ThemeMode.light);
  });

  test('seçim saklanır, saklanamazsa yine uygulanır', () async {
    await themes.select(ThemeMode.dark);
    verify(() => preferences.setString('theme_mode', 'dark')).called(1);

    when(() => preferences.setString(any(), any()))
        .thenThrow(AppException(AppErrorKind.unknown));
    await themes.select(ThemeMode.system);
    expect(themes.mode, ThemeMode.system);
  });
}
