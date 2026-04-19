import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/theme/app_colors.dart';
import 'package:uniearn/widgets/primary_button.dart';

void main() {
  group('PrimaryButton', () {
    testWidgets('fires onPressed on tap when enabled', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: '送出', onPressed: () => tapped++),
        ),
      ));
      await tester.tap(find.text('送出'));
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('shows disabled background when onPressed is null',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: '送出', onPressed: null),
        ),
      ));
      final ink = tester.widget<Ink>(find.byType(Ink));
      final deco = ink.decoration as BoxDecoration;
      expect(deco.color, AppColors.neutral300);
    });

    testWidgets('uses ctaGreen when enabled (Figma alignment)',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: '登入', onPressed: () {}),
        ),
      ));
      final ink = tester.widget<Ink>(find.byType(Ink));
      final deco = ink.decoration as BoxDecoration;
      expect(deco.color, AppColors.ctaGreen);
    });
  });
}
