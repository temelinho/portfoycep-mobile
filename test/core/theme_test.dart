import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/theme/app_theme.dart';
import 'package:portfoycep/core/theme/avatar_colors.dart';
import 'package:portfoycep/core/theme/status_colors.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  final themes = {'açık': AppTheme.light, 'koyu': AppTheme.dark};

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    test('$name temada metinler en az 4,5:1 kontrast sağlar', () {
      final scheme = theme.colorScheme;
      final background = theme.scaffoldBackgroundColor;
      final status = theme.extension<StatusColors>()!;
      final pairs = {
        'ana düğme': (scheme.primary, scheme.onPrimary),
        'tehlikeli düğme': (scheme.error, scheme.onError),
        'kart metni': (scheme.surface, scheme.onSurface),
        'kart ikincil metni': (scheme.surface, scheme.onSurfaceVariant),
        'zemin metni': (background, scheme.onSurface),
        'zemin ikincil metni': (background, scheme.onSurfaceVariant),
        'metin düğmesi': (background, scheme.primary),
        'vurgulu yüzey': (scheme.primaryContainer, scheme.onPrimaryContainer),
        'sayı kutusu': (scheme.surfaceContainer, scheme.onSurface),
        'sayı kutusu ikincil metni': (
          scheme.surfaceContainer,
          scheme.onSurfaceVariant,
        ),
        for (final (index, pair) in AvatarColors.all.indexed)
          'baş harf rengi $index': (pair.background, pair.foreground),
        for (final tone in StatusTone.values)
          tone.name: (status.of(tone).background, status.of(tone).foreground),
      };

      for (final MapEntry(key: label, value: pair) in pairs.entries) {
        expect(contrast(pair.$1, pair.$2), greaterThan(4.5), reason: label);
      }
    });
  }

  test('durum renkleri temalar arasında geçiş yapabilir', () {
    final end = StatusColors.light.lerp(StatusColors.dark, 1);
    for (final tone in StatusTone.values) {
      expect(end.of(tone).background, StatusColors.dark.of(tone).background);
    }
  });
}
