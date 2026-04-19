import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/mock/mock_users.dart';
import '../../models/task.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/task_card.dart';
import '../../widgets/task_status_badge.dart';
import '../../widgets/ue_top_nav.dart';

class TaskDetailPage extends ConsumerWidget {
  final String taskId;
  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(taskByIdProvider(taskId));
    final me = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    if (task == null) {
      return Scaffold(
        appBar: const UeTopNav(
          showLogo: false,
          showBack: true,
          title: '任務詳情',
          showBell: false,
          showWallet: false,
        ),
        body: const EmptyState(
          icon: Icons.search_off,
          title: '找不到這筆任務',
        ),
      );
    }

    final publisher = MockUsers.byId(task.publisherId);
    final isOwn = task.publisherId == me.id;
    final isAccepted = task.hunterId == me.id;
    final isPending = task.status == TaskStatus.pending;

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '任務詳情',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s16),
        children: [
          Container(
            padding: const EdgeInsets.all(Sp.s4),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: Rad.br16,
              border: Border.all(color: cs.outline),
              boxShadow: Elev.e1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CategoryPill(category: task.category),
                    const SizedBox(width: Sp.s2),
                    if (task.isUrgent) const UrgentPill(),
                    const Spacer(),
                    TaskStatusBadge(status: task.status),
                  ],
                ),
                const SizedBox(height: Sp.s4),
                Text(task.title, style: textTheme.headlineMedium),
                const SizedBox(height: Sp.s3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Sp.s4,
                    vertical: Sp.s3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.highlight,
                    borderRadius: Rad.br12,
                    border:
                        Border.all(color: AppColors.neutral900, width: 1),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '懸賞金',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.neutral900,
                        ),
                      ),
                      const SizedBox(width: Sp.s3),
                      Hero(
                        tag: 'task-reward-${task.id}',
                        child: Material(
                          color: Colors.transparent,
                          child: Text(
                            '${task.reward.toStringAsFixed(0)} UC',
                            style: textTheme.displayLarge?.copyWith(
                              color: AppColors.neutral900,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isOwn) ...[
                  const SizedBox(height: Sp.s2),
                  _HunterFeeNote(reward: task.reward),
                ],
                const Divider(height: Sp.s6),
                _InfoRow(
                  icon: Icons.place_outlined,
                  label: '地點',
                  value: task.location,
                ),
                const SizedBox(height: Sp.s2),
                _InfoRow(
                  icon: Icons.schedule,
                  label: '截止時間',
                  value: task.deadline == null
                      ? '不限時間'
                      : DateFormat('yyyy/MM/dd HH:mm:ss')
                          .format(task.deadline!),
                ),
                const SizedBox(height: Sp.s2),
                _InfoRow(
                  icon: Icons.event_outlined,
                  label: '發布時間',
                  value:
                      DateFormat('yyyy/MM/dd HH:mm:ss').format(task.createdAt),
                ),
                if (task.description != null) ...[
                  const SizedBox(height: Sp.s4),
                  Text('備註', style: textTheme.labelLarge),
                  const SizedBox(height: Sp.s1),
                  Text(task.description!, style: textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          const SizedBox(height: Sp.s4),
          _UserCard(user: publisher, label: '發單者'),
          const SizedBox(height: Sp.s4),
          if (isOwn)
            Container(
              padding: const EdgeInsets.all(Sp.s3),
              decoration: BoxDecoration(
                color: AppColors.accent200,
                borderRadius: Rad.br12,
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_outline,
                      color: AppColors.primary700),
                  const SizedBox(width: Sp.s2),
                  Expanded(
                    child: Text(
                      '這是你發布的任務',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary900,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/tasks/$taskId/progress'),
                    child: const Text('查看進度'),
                  ),
                ],
              ),
            )
          else if (isAccepted)
            Column(
              children: [
                PrimaryButton(
                  label: '輸入暗號完成任務',
                  icon: Icons.lock_open_outlined,
                  onPressed: () => context.push('/tasks/$taskId/verify'),
                ),
                const SizedBox(height: Sp.s2),
                SecondaryButton(
                  label: '聯絡發單者',
                  icon: Icons.chat_bubble_outline,
                  expanded: true,
                  onPressed: () => context.push('/chats/$taskId'),
                ),
              ],
            )
          else if (!isPending)
            Container(
              padding: const EdgeInsets.all(Sp.s3),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: Rad.br12,
                border: Border.all(color: cs.outline),
              ),
              child: Text(
                task.status == TaskStatus.inProgress
                    ? '此任務已被接走'
                    : task.status == TaskStatus.completed
                        ? '此任務已完成'
                        : '此任務已取消',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: '詢問',
                    icon: Icons.chat_bubble_outline,
                    expanded: true,
                    onPressed: () => context.push('/chats/$taskId'),
                  ),
                ),
                const SizedBox(width: Sp.s3),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: '一鍵接單',
                    icon: Icons.bolt,
                    onPressed: () => _accept(context, ref, task),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _accept(BuildContext context, WidgetRef ref, Task task) {
    final me = ref.read(currentUserProvider);
    final ok = ref.read(tasksProvider.notifier).acceptTask(
          taskId: task.id,
          hunterId: me.id,
        );
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('此任務已被接走')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('接單成功'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: '反悔',
          onPressed: () {
            ref.read(tasksProvider.notifier).unacceptTask(
                  taskId: task.id,
                  hunterId: me.id,
                );
            if (context.mounted) context.go('/home');
          },
        ),
      ),
    );
    context.push('/tasks/${task.id}/verify');
  }
}

class _HunterFeeNote extends StatelessWidget {
  final double reward;
  const _HunterFeeNote({required this.reward});

  @override
  Widget build(BuildContext context) {
    final fee = computePlatformFee(reward);
    final net = reward - fee;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        const Icon(Icons.percent, size: 14, color: AppColors.textMuted),
        const SizedBox(width: Sp.s1),
        Expanded(
          child: Text(
            '完成後實領 ${net.toStringAsFixed(0)} UC (扣 10% 平台手續費 ${fee.toStringAsFixed(0)} UC)',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: Sp.s2),
        SizedBox(
          width: 72,
          child: Text(label, style: textTheme.bodySmall),
        ),
        Expanded(
          child: Text(value, style: textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  final User user;
  final String label;
  const _UserCard({required this.user, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s4),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: Rad.br16,
        border: Border.all(color: cs.outline),
        boxShadow: Elev.e1,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.accent200,
            child: Text(
              user.displayName.characters.first,
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.primary700,
              ),
            ),
          ),
          const SizedBox(width: Sp.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted)),
                Text(user.displayName, style: textTheme.titleMedium),
                Text('@${user.username}', style: textTheme.bodySmall),
                const SizedBox(height: Sp.s1),
                Text(user.university, style: textTheme.bodySmall),
                const SizedBox(height: Sp.s1),
                Row(
                  children: [
                    StarRating(value: user.rating, size: 14),
                    const SizedBox(width: Sp.s1),
                    Text(
                      '${user.rating.toStringAsFixed(1)}  (${user.ratingCount})',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

