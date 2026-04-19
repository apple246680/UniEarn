import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class StarRating extends StatelessWidget {
  final double value;
  final int max;
  final double size;
  final Color filled;
  final Color empty;
  final ValueChanged<int>? onChanged;

  const StarRating({
    super.key,
    required this.value,
    this.max = 5,
    this.size = 20,
    this.filled = AppColors.highlight,
    this.empty = AppColors.neutral300,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final stars = <Widget>[];
    for (int i = 1; i <= max; i++) {
      final isFilled = i <= value.round();
      final icon = Icon(
        isFilled ? Icons.star : Icons.star_outline,
        size: size,
        color: isFilled ? filled : empty,
      );
      stars.add(
        onChanged == null
            ? icon
            : GestureDetector(
                onTap: () => onChanged!(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: icon,
                ),
              ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }
}
