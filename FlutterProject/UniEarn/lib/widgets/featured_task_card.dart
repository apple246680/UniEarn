import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import 'primary_button.dart';
import 'secondary_button.dart';
import 'task_card.dart';

/// Expanded, "featured" variant of a task card — yellow highlight bg + inline
/// 一鍵接單 / 詢問 CTAs. Matches Figma MVP v2 node 8:3 home hero card.
class FeaturedTaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onAccept;
  final VoidCallback onAsk;
  final VoidCallback? onTap;

  const FeaturedTaskCard({
    super.key,
    required this.task,
    required this.onAccept,
    required this.onAsk,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.highlight,
      borderRadius: Rad.br16,
      child: InkWell(
        borderRadius: Rad.br16,
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.highlight,
            borderRadius: Rad.br16,
            border: Border.all(color: AppColors.neutral900, width: 1),
            boxShadow: Elev.e1,
          ),
          child: Padding(
            padding: const EdgeInsets.all(Sp.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CategoryPill(category: task.category),
                    const SizedBox(width: Sp.s2),
                    if (task.isUrgent) const UrgentPill(),
                    const Spacer(),
                    Hero(
                      tag: 'task-reward-${task.id}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          '${task.reward.toStringAsFixed(0)} UC',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.neutral900,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s3),
                Text(
                  task.title,
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.neutral900,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: Sp.s3),
                Container(
                  padding: const EdgeInsets.all(Sp.s3),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.7),
                    borderRadius: Rad.br12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Line(
                        icon: Icons.place_outlined,
                        text: task.location,
                      ),
                      if (task.deadline != null) ...[
                        const SizedBox(height: 6),
                        _Line(
                          icon: Icons.schedule,
                          text:
                              '截止 ${DateFormat('yyyy/MM/dd HH:mm').format(task.deadline!)}',
                        ),
                      ],
                      if (task.description != null &&
                          task.description!.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _Line(
                          icon: Icons.sticky_note_2_outlined,
                          text: task.description!,
                          maxLines: 2,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Sp.s3),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        label: '一鍵接單',
                        icon: Icons.bolt,
                        onPressed: onAccept,
                      ),
                    ),
                    const SizedBox(width: Sp.s2),
                    Expanded(
                      child: SecondaryButton(
                        label: '詢問',
                        icon: Icons.chat_bubble_outline,
                        expanded: true,
                        onPressed: onAsk,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final String text;
  final int maxLines;
  const _Line({
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.neutral700),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.neutral900,
                ),
          ),
        ),
      ],
    );
  }
}
