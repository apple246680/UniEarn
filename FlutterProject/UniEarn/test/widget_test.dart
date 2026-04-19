import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uniearn/theme/app_colors.dart';

void main() {
  test('v2 theme color tokens are correct', () {
    expect(AppColors.primary700, const Color(0xFF0D4F5F));
    expect(AppColors.accent500, const Color(0xFF6ECECE));
    expect(AppColors.ctaGreen, const Color(0xFF22C55E));
    expect(AppColors.highlight, const Color(0xFFFDE047));
    expect(AppColors.cta, AppColors.ctaGreen);
    expect(AppColors.brand, AppColors.primary700);
  });
}
