import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/data/mock/mock_tasks.dart';
import 'package:uniearn/models/task.dart';
import 'package:uniearn/theme/app_colors.dart';
import 'package:uniearn/widgets/category_chip.dart';
import 'package:uniearn/widgets/primary_button.dart';
import 'package:uniearn/widgets/task_card.dart';

/// Golden locks on the v2-themed shell widgets: TaskCard (composite),
/// PrimaryButton (CTA colour), CategoryChip (per-category colour mapping).
/// Uses a minimal ThemeData so GoogleFonts.inter() isn't triggered in a
/// no-network test environment. Colours still come from AppColors.
/// Regenerate with: flutter test test/goldens --update-goldens
void main() {
  testWidgets('TaskCard renders with v2 theme', (tester) async {
    final task = MockTasks.byId('t3'); // urgent lifehack, 150 UC
    await _pump(
      tester,
      SizedBox(width: 360, child: TaskCard(task: task)),
    );
    await expectLater(
      find.byType(TaskCard),
      matchesGoldenFile('task_card.png'),
    );
  });

  testWidgets('PrimaryButton renders with CTA green', (tester) async {
    await _pump(
      tester,
      SizedBox(
        width: 280,
        child: PrimaryButton(
          label: '確認發布',
          icon: Icons.check,
          onPressed: () {},
        ),
      ),
    );
    await expectLater(
      find.byType(PrimaryButton),
      matchesGoldenFile('primary_button.png'),
    );
  });

  testWidgets('CategoryChip renders all 4 categories', (tester) async {
    await _pump(
      tester,
      const _CategoryChipRow(),
    );
    await expectLater(
      find.byType(_CategoryChipRow),
      matchesGoldenFile('category_chips.png'),
    );
  });
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  final theme = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary700,
      onPrimary: AppColors.white,
      secondary: AppColors.accent600,
      onSecondary: AppColors.white,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.textPrimary,
      outline: AppColors.border,
    ),
  );
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: Scaffold(
      backgroundColor: AppColors.white,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(child: child),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

class _CategoryChipRow extends StatelessWidget {
  const _CategoryChipRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 440,
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final c in TaskCategory.values) CategoryChip(category: c),
        ],
      ),
    );
  }
}
