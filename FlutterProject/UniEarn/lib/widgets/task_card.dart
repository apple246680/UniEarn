import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import 'task_status_badge.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final bool showStatus;

  /// Overrides the displayed reward amount (e.g. net of fee on hunter side).
  /// When null, shows task.reward.
  final double? displayReward;

  /// Small caption shown under the reward, e.g. "實領" on hunter side.
  final String? rewardCaption;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.showStatus = false,
    this.displayReward,
    this.rewardCaption,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      borderRadius: Rad.br16,
      child: InkWell(
        borderRadius: Rad.br16,
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: Rad.br16,
            border: Border.all(color: cs.outline),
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
                    if (showStatus) TaskStatusBadge(status: task.status),
                  ],
                ),
                const SizedBox(height: Sp.s3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: Sp.s3),
                    Hero(
                      tag: 'task-reward-${task.id}',
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${(displayReward ?? task.reward).toStringAsFixed(0)} UC',
                              style: textTheme.headlineMedium?.copyWith(
                                color: cs.primary,
                              ),
                            ),
                            if (rewardCaption != null)
                              Text(
                                rewardCaption!,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s3),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        task.location,
                        style: textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: Sp.s3),
                    const Icon(
                      Icons.schedule,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _relativeCreated(task.createdAt),
                      style: textTheme.bodySmall,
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

  static String _relativeCreated(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return '剛剛';
    if (diff.inMinutes < 60) return '${diff.inMinutes} 分鐘前';
    if (diff.inHours < 24) return '${diff.inHours} 小時前';
    return '${diff.inDays} 天前';
  }
}

class CategoryPill extends StatelessWidget {
  final TaskCategory category;
  const CategoryPill({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s2, vertical: 2),
      decoration: BoxDecoration(
        color: category.background,
        borderRadius: Rad.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 12, color: category.foreground),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: category.foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class UrgentPill extends StatelessWidget {
  const UrgentPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s2, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.warning,
        borderRadius: Rad.brPill,
      ),
      child: Text(
        '急件',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.neutral900,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
