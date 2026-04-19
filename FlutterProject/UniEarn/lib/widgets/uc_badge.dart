import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class UcBadge extends StatelessWidget {
  final double balance;
  final VoidCallback? onTap;
  final bool compact;

  const UcBadge({
    super.key,
    required this.balance,
    this.onTap,
    this.compact = true,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: Rad.brPill,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Sp.s3 : Sp.s4,
          vertical: Sp.s2,
        ),
        decoration: BoxDecoration(
          color: AppColors.highlight,
          borderRadius: Rad.brPill,
          border: Border.all(color: AppColors.neutral900, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${balance.toStringAsFixed(0)} UC',
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.neutral900,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
