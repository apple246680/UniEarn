import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Inter-based TextTheme. All sizes/weights per IMPLEMENTATION_SPEC §3.2.
class AppTypography {
  AppTypography._();

  static TextTheme buildTextTheme() {
    const base = TextStyle(color: AppColors.textPrimary);

    return TextTheme(
      displayLarge: GoogleFonts.inter(
        textStyle: base,
        fontSize: 48,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      headlineLarge: GoogleFonts.inter(
        textStyle: base,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      headlineMedium: GoogleFonts.inter(
        textStyle: base,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      titleLarge: GoogleFonts.inter(
        textStyle: base,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      titleMedium: GoogleFonts.inter(
        textStyle: base,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      bodyLarge: GoogleFonts.inter(
        textStyle: base,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        textStyle: base,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.inter(
        textStyle: base.copyWith(color: AppColors.textMuted),
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      labelLarge: GoogleFonts.inter(
        textStyle: base,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      labelMedium: GoogleFonts.inter(
        textStyle: base,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.2,
      ),
      labelSmall: GoogleFonts.inter(
        textStyle: base,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    );
  }
}
