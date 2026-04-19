import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class CategoryChip extends StatelessWidget {
  final TaskCategory category;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip({
    super.key,
    required this.category,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: Rad.br16,
      onTap: onTap,
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s3,
          vertical: Sp.s3,
        ),
        decoration: BoxDecoration(
          color: category.background,
          borderRadius: Rad.br16,
          boxShadow: selected ? Elev.e2 : Elev.e1,
          border: selected
              ? Border.all(color: AppColors.primary900, width: 2)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.icon, size: 28, color: category.foreground),
            const SizedBox(height: Sp.s1),
            Text(
              category.label,
              style: textTheme.labelMedium?.copyWith(
                color: category.foreground,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
