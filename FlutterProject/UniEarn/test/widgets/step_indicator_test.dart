import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/theme/app_colors.dart';
import 'package:uniearn/widgets/step_indicator.dart';

void main() {
  testWidgets('StepIndicator highlights up to currentStep', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: StepIndicator(currentStep: 2, totalSteps: 4),
      ),
    ));

    final segments = tester.widgetList<Container>(find.byType(Container));
    int highlighted = 0;
    int dim = 0;
    for (final c in segments) {
      final deco = c.decoration as BoxDecoration?;
      if (deco == null) continue;
      if (deco.color == AppColors.primary700) highlighted++;
      if (deco.color == AppColors.neutral300) dim++;
    }
    expect(highlighted, 2);
    expect(dim, 2);
  });
}
