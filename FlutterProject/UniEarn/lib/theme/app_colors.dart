import 'package:flutter/material.dart';

/// UniEarn v2 color palette derived from the Logo (teal mortarboard + green U).
///
/// Source of truth: docs/IMPLEMENTATION_SPEC.md §3.1.
/// Do not introduce Style-A purple tokens here.
class AppColors {
  AppColors._();

  // Primary (teal, from the mortarboard in the logo)
  static const Color primary900 = Color(0xFF072A33);
  static const Color primary800 = Color(0xFF0A3D4A);
  static const Color primary700 = Color(0xFF0D4F5F); // Base brand
  static const Color primary600 = Color(0xFF11697D);
  static const Color primary500 = Color(0xFF168396);
  static const Color primary400 = Color(0xFF1FA3B8);
  static const Color primary300 = Color(0xFF4DBDD0);

  // Accent (bright teal/green, from the U in the logo)
  static const Color accent800 = Color(0xFF2E8A8A);
  static const Color accent700 = Color(0xFF3EA8A8);
  static const Color accent600 = Color(0xFF50BABA); // CTA base
  static const Color accent500 = Color(0xFF6ECECE);
  static const Color accent400 = Color(0xFF8EDADA);
  static const Color accent300 = Color(0xFFB0E7E7);
  static const Color accent200 = Color(0xFFD4F3F3);

  // Neutral
  static const Color neutral900 = Color(0xFF1A1A2E);
  static const Color neutral700 = Color(0xFF374151);
  static const Color neutral500 = Color(0xFF6B7280);
  static const Color neutral400 = Color(0xFF9CA3AF);
  static const Color neutral300 = Color(0xFFD1D5DB);
  static const Color neutral100 = Color(0xFFF3F4F6);
  static const Color white = Color(0xFFFFFFFF);

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // v2 CTA green (from Figma B — green Block-style CTA per Style-A legacy,
  // carried into the v2 palette for any primary action button).
  static const Color ctaGreen = Color(0xFF22C55E);
  static const Color ctaGreenDark = Color(0xFF16A34A);

  // v2 Highlight yellow — used for UC balance chip, 暗號 card, 50 UC badge.
  // Distinct from `warning` (急件 amber).
  static const Color highlight = Color(0xFFFDE047);
  static const Color highlightFg = neutral900;

  // Semantic aliases
  static const Color brand = primary700;
  static const Color cta = ctaGreen;
  static const Color bg = white;
  static const Color surface = neutral100;
  static const Color textPrimary = neutral900;
  static const Color textMuted = neutral500;
  static const Color border = neutral300;
  static const Color borderFocus = primary700;
}
