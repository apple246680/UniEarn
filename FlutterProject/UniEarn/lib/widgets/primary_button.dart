import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;
  final Color? background;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expanded = true,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final bg = background ?? AppColors.cta;
    final disabled = onPressed == null || isLoading;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.white,
            ),
          )
        else if (icon != null) ...[
          Icon(icon, size: 20, color: AppColors.white),
          const SizedBox(width: Sp.s2),
        ],
        if (!isLoading)
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.white,
                  fontSize: 16,
                ),
          ),
      ],
    );

    final button = InkWell(
      borderRadius: Rad.br12,
      onTap: disabled ? null : onPressed,
      child: Ink(
        decoration: BoxDecoration(
          color: disabled ? AppColors.neutral300 : bg,
          borderRadius: Rad.br12,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Sp.s6,
            vertical: Sp.s3,
          ),
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
