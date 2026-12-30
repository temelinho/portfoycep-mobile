import 'package:flutter/material.dart';

import 'app_dimens.dart';
import 'status_colors.dart';

abstract final class AppTheme {
  static final light = _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF0F5B66)).copyWith(
      primary: const Color(0xFF0F5B66),
      onPrimary: const Color(0xFFFFFFFF),
      surface: const Color(0xFFFFFFFF),
      onSurface: const Color(0xFF172124),
      onSurfaceVariant: const Color(0xFF53646A),
      error: const Color(0xFFB3261E),
      onError: const Color(0xFFFFFFFF),
    ),
    background: const Color(0xFFF7F9F9),
    statusColors: StatusColors.light,
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F5B66),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF7FD0DB),
      onPrimary: const Color(0xFF00363E),
      surface: const Color(0xFF1A2225),
      onSurface: const Color(0xFFE2E8EA),
      onSurfaceVariant: const Color(0xFFA6B5BA),
      error: const Color(0xFFF2B8B5),
      onError: const Color(0xFF601410),
    ),
    background: const Color(0xFF101618),
    statusColors: StatusColors.dark,
  );

  static ThemeData _build(
    ColorScheme scheme, {
    required Color background,
    required StatusColors statusColors,
  }) {
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
    );
    const buttonSize = Size(AppSizes.minTouchTarget, AppSizes.minTouchTarget);
    final base = ThemeData(colorScheme: scheme);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      extensions: [statusColors],
      textTheme: base.textTheme.copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: 22),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 14),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          fontSize: 12,
          color: scheme.onSurfaceVariant,
        ),
        // Used for prices.
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    );
  }
}
