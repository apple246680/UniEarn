import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/theme/app_colors.dart';

/// Visual lock on the v2 palette. If a token is retuned, the swatch grid
/// changes and this test fails. Regenerate with:
///   flutter test test/goldens --update-goldens
void main() {
  testWidgets('v2 palette renders expected swatches', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: EdgeInsets.all(8),
          child: _PaletteGrid(),
        ),
      ),
    ));
    await expectLater(
      find.byType(_PaletteGrid),
      matchesGoldenFile('palette.png'),
    );
  });
}

const _swatches = <Color>[
  AppColors.primary900,
  AppColors.primary800,
  AppColors.primary700,
  AppColors.primary600,
  AppColors.primary500,
  AppColors.primary400,
  AppColors.primary300,
  AppColors.accent800,
  AppColors.accent700,
  AppColors.accent600,
  AppColors.accent500,
  AppColors.accent400,
  AppColors.accent300,
  AppColors.accent200,
  AppColors.neutral900,
  AppColors.neutral700,
  AppColors.neutral500,
  AppColors.neutral400,
  AppColors.neutral300,
  AppColors.neutral100,
  AppColors.white,
  AppColors.success,
  AppColors.warning,
  AppColors.error,
  AppColors.info,
  AppColors.ctaGreen,
  AppColors.ctaGreenDark,
  AppColors.highlight,
];

class _PaletteGrid extends StatelessWidget {
  const _PaletteGrid();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 480,
      child: Wrap(
        children: [
          for (final c in _swatches)
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: c,
                border: Border.all(color: Colors.black12),
              ),
            ),
        ],
      ),
    );
  }
}
