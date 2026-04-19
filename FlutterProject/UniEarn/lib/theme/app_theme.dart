import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData build() => buildLight();

  static ThemeData buildLight() {
    final textTheme = AppTypography.buildTextTheme();

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary700,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.primary300,
      onPrimaryContainer: AppColors.primary900,
      secondary: AppColors.accent600,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.accent200,
      onSecondaryContainer: AppColors.primary900,
      tertiary: AppColors.accent500,
      onTertiary: AppColors.primary900,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textMuted,
      outline: AppColors.border,
      outlineVariant: AppColors.neutral100,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 24),
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 24),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Sp.s4,
          vertical: Sp.s3,
        ),
        border: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(
            color: AppColors.borderFocus,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.neutral900,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.white),
        shape: const RoundedRectangleBorder(borderRadius: Rad.br12),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: AppColors.white,
        shape: const RoundedRectangleBorder(borderRadius: Rad.br16),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      splashFactory: InkRipple.splashFactory,
      splashColor: AppColors.accent200.withValues(alpha: 0.5),
      highlightColor: AppColors.accent200.withValues(alpha: 0.3),
    );
  }

  static ThemeData buildDark() {
    final textTheme = AppTypography.buildTextTheme().apply(
      bodyColor: const Color(0xFFE5E7EB),
      displayColor: AppColors.white,
    );

    const darkBg = Color(0xFF0F1A1E);
    const darkSurface = Color(0xFF152730);
    const darkBorder = Color(0xFF2A3A44);
    const darkMuted = Color(0xFF9CA3AF);

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.accent500,
      onPrimary: AppColors.primary900,
      primaryContainer: AppColors.primary700,
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.accent600,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.primary800,
      onSecondaryContainer: AppColors.accent300,
      tertiary: AppColors.accent500,
      onTertiary: AppColors.primary900,
      error: AppColors.error,
      onError: AppColors.white,
      surface: darkSurface,
      onSurface: AppColors.white,
      onSurfaceVariant: darkMuted,
      outline: darkBorder,
      outlineVariant: const Color(0xFF1C2D36),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBg,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: darkBg,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.white, size: 24),
      ),
      iconTheme: const IconThemeData(color: AppColors.white, size: 24),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Sp.s4,
          vertical: Sp.s3,
        ),
        border: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Rad.br12,
          borderSide: const BorderSide(
            color: AppColors.accent500,
            width: 1.5,
          ),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: darkMuted),
      ),
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.neutral900,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.white),
        shape: const RoundedRectangleBorder(borderRadius: Rad.br12),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: darkSurface,
        shape: const RoundedRectangleBorder(borderRadius: Rad.br16),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
