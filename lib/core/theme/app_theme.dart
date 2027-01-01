import 'package:flutter/material.dart';

import 'app_dimens.dart';
import 'status_colors.dart';

abstract final class AppTheme {
  static const _seed = Color(0xFF7040CC);

  static final light = _build(
    ColorScheme.fromSeed(seedColor: _seed).copyWith(
      primary: _seed,
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFF1ECFB),
      onPrimaryContainer: const Color(0xFF5B2EB1),
      secondaryContainer: const Color(0xFFF1ECFB),
      onSecondaryContainer: const Color(0xFF5B2EB1),
      surface: const Color(0xFFFFFFFF),
      onSurface: const Color(0xFF1D1D1F),
      onSurfaceVariant: const Color(0xFF65656B),
      surfaceContainerLow: const Color(0xFFFFFFFF),
      surfaceContainer: const Color(0xFFF7F4FC),
      surfaceContainerHigh: const Color(0xFFFFFFFF),
      outline: const Color(0xFF8B8496),
      outlineVariant: const Color(0xFFE6E0EE),
      error: const Color(0xFFB3261E),
      onError: const Color(0xFFFFFFFF),
    ),
    background: const Color(0xFFFFFFFF),
    statusColors: StatusColors.light,
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFD6BDFF),
      onPrimary: const Color(0xFF2A1259),
      primaryContainer: const Color(0xFF2E2760),
      onPrimaryContainer: const Color(0xFFD6BDFF),
      secondaryContainer: const Color(0xFF2E2760),
      onSecondaryContainer: const Color(0xFFD6BDFF),
      surface: const Color(0xFF151A38),
      onSurface: const Color(0xFFF8F7FF),
      onSurfaceVariant: const Color(0xFFC6CBE2),
      surfaceContainerLow: const Color(0xFF151A38),
      surfaceContainer: const Color(0xFF151A38),
      surfaceContainerHigh: const Color(0xFF1C2246),
      outline: const Color(0xFF7D86B4),
      outlineVariant: const Color(0xFF2C3360),
      error: const Color(0xFFF2B8B5),
      onError: const Color(0xFF601410),
    ),
    background: const Color(0xFF0A0E27),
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
    const buttonSize = Size(AppSizes.minTouchTarget, AppSizes.button);
    final base = ThemeData(colorScheme: scheme);
    final text = base.textTheme;
    final buttonText = text.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      extensions: [statusColors],
      textTheme: text.copyWith(
        // Greets the user on the sign-in page.
        headlineMedium: text.headlineMedium?.copyWith(
          fontSize: 32,
          height: 1.08,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.1,
        ),
        // Used for prices and numbers.
        headlineSmall: text.headlineSmall?.copyWith(
          fontSize: 26,
          height: 1.15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontSize: 24,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.7,
        ),
        titleMedium: text.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 14),
        bodySmall: text.bodySmall?.copyWith(
          fontSize: 12,
          color: scheme.onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.7,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: background,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: background,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.primary),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: text.bodyLarge?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        subtitleTextStyle: text.bodySmall?.copyWith(
          fontSize: 13,
          color: scheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size.square(AppSizes.minTouchTarget),
          shape: controlShape,
          textStyle: buttonText?.copyWith(fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 18,
        ),
        border: inputBorder(scheme.outline),
        enabledBorder: inputBorder(scheme.outlineVariant),
        disabledBorder: inputBorder(scheme.outlineVariant),
        focusedBorder: inputBorder(scheme.primary, 2),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error, 2),
      ),
    );
  }
}
