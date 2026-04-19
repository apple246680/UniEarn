import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/mock/mock_users.dart';
import '../../models/task.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tasks_provider.dart' show computePlatformFee, tasksProvider, taskByIdProvider;
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/ue_modal.dart';
import '../../widgets/ue_top_nav.dart';

class TaskInProgressPage extends ConsumerWidget {
  final String taskId;
  const TaskInProgressPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(taskByIdProvider(taskId));
    final me = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;

    if (task == null) {
      return Scaffold(
        appBar: const UeTopNav(
          showLogo: false,
          showBack: true,
          title: '任務進度',
          showBell: false,
          showWallet: false,
        ),
        body: const EmptyState(icon: Icons.search_off, title: '找不到這筆任務'),
      );
    }

    final hunter =
        task.hunterId == null ? null : MockUsers.byId(task.hunterId!);
    final publisher = MockUsers.byId(task.publisherId);
    final isPublisher = task.publisherId == me.id;
    final isHunter = task.hunterId == me.id;
    final counterpart = isPublisher ? hunter : publisher;
    final counterpartLabel = isPublisher ? '獵人' : '發單者';
    final stepIndex = switch (task.status) {
      TaskStatus.pending => 0,
      TaskStatus.inProgress => 2,
      TaskStatus.completed => 3,
      TaskStatus.cancelled => 3,
    };

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '任務進度',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s16),
        children: [
          _Stepper(
              current: stepIndex,
              cancelled: task.status == TaskStatus.cancelled),
          const SizedBox(height: Sp.s6),
          Text(task.title, style: textTheme.titleLarge),
          const SizedBox(height: Sp.s1),
          Text(
            _paymentSummary(
              reward: task.reward,
              isPublisher: isPublisher,
              isHunter: isHunter,
            ),
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: Sp.s6),
          if (isPublisher && task.status == TaskStatus.inProgress)
            _CodeCard(code: task.verificationCode, taskId: task.id),
          if (isHunter && task.status == TaskStatus.inProgress) ...[
            Container(
              padding: const EdgeInsets.all(Sp.s4),
              decoration: BoxDecoration(
                color: AppColors.accent200,
                borderRadius: Rad.br16,
                border: Border.all(color: AppColors.primary700, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 20, color: AppColors.primary700),
                  const SizedBox(width: Sp.s2),
                  Expanded(
                    child: Text(
                      '請發單者當面告知或掃描 QR,取得 4 碼暗號',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary900),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Sp.s3),
            PrimaryButton(
              label: '輸入暗號完成任務',
              icon: Icons.lock_open_outlined,
              onPressed: () => context.push('/tasks/${task.id}/verify'),
            ),
          ],
          if (isPublisher && task.status == TaskStatus.completed)
            Container(
              padding: const EdgeInsets.all(Sp.s4),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: Rad.br16,
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppColors.white, size: 32),
                  const SizedBox(width: Sp.s3),
                  Expanded(
                    child: Text(
                      '任務已完成, UC 已撥款給獵人',
                      style: textTheme.titleMedium
                          ?.copyWith(color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Sp.s6),
          if (counterpart != null) ...[
            Text(counterpartLabel, style: textTheme.labelLarge),
            const SizedBox(height: Sp.s2),
            Container(
              padding: const EdgeInsets.all(Sp.s4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: Rad.br16,
                border: Border.all(color: AppColors.border),
                boxShadow: Elev.e1,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.accent200,
                    child: Text(
                      counterpart.displayName.characters.first,
                      style: textTheme.titleLarge
                          ?.copyWith(color: AppColors.primary700),
                    ),
                  ),
                  const SizedBox(width: Sp.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(counterpart.displayName,
                            style: textTheme.titleMedium),
                        Row(
                          children: [
                            StarRating(value: counterpart.rating, size: 14),
                            const SizedBox(width: Sp.s1),
                            Text(
                              counterpart.rating.toStringAsFixed(1),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Sp.s6),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: '聊天',
                  icon: Icons.chat_bubble_outline,
                  expanded: true,
                  onPressed: () => context.push('/chats/$taskId'),
                ),
              ),
              const SizedBox(width: Sp.s3),
              if (task.status == TaskStatus.completed)
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: '給對方評價',
                    icon: Icons.star_outline,
                    onPressed: () => context.push('/tasks/$taskId/rate'),
                  ),
                )
              else if (isPublisher && task.status == TaskStatus.inProgress)
                Expanded(
                  child: SecondaryButton(
                    label: '取消任務',
                    icon: Icons.cancel_outlined,
                    destructive: true,
                    expanded: true,
                    onPressed: () => _cancel(context, ref, task),
                  ),
                ),
            ],
          ),
          if (isPublisher && task.status == TaskStatus.inProgress) ...[
            const SizedBox(height: Sp.s3),
            PrimaryButton(
              label: '模擬獵人輸入暗號 (Demo)',
              icon: Icons.lock_open_outlined,
              background: AppColors.primary700,
              onPressed: () => context.push('/tasks/$taskId/verify'),
            ),
            const SizedBox(height: Sp.s1),
            Text(
              '正常流程由獵人在自己的 App 輸入暗號;此捷徑僅供 demo 測試流程',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  String _paymentSummary({
    required double reward,
    required bool isPublisher,
    required bool isHunter,
  }) {
    final fee = computePlatformFee(reward);
    final rewardStr = reward.toStringAsFixed(0);
    final feeStr = fee.toStringAsFixed(0);
    if (isPublisher) {
      final total = reward + fee;
      return '你共支付 ${total.toStringAsFixed(0)} UC (懸賞 $rewardStr + 手續費 $feeStr)';
    }
    if (isHunter) {
      final net = reward - fee;
      return '完成後實領 ${net.toStringAsFixed(0)} UC (扣 10% 手續費 $feeStr UC)';
    }
    return '$rewardStr UC 已託管';
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, Task task) async {
    final ok = await UeModal.confirm(
      context: context,
      title: '確定取消任務?',
      body: '取消後 UC 將退回你的錢包,此動作無法復原。',
      confirmLabel: '確定取消',
      cancelLabel: '不取消',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    ref.read(tasksProvider.notifier).cancelTask(
          taskId: task.id,
          actorId: task.publisherId,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('任務已取消,UC 已退回')),
      );
      context.go('/my-tasks');
    }
  }
}

class _Stepper extends StatelessWidget {
  final int current;
  final bool cancelled;
  const _Stepper({required this.current, required this.cancelled});

  @override
  Widget build(BuildContext context) {
    final labels = ['發布', '接單', '進行中', '完成'];
    return Row(
      children: [
        for (int i = 0; i < labels.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                _buildCircle(i),
                const SizedBox(height: Sp.s1),
                Text(labels[i],
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (i < labels.length - 1)
            Container(
              width: 16,
              height: 2,
              color: i < current
                  ? (cancelled ? AppColors.neutral400 : AppColors.ctaGreen)
                  : AppColors.neutral300,
            ),
        ],
      ],
    );
  }

  Widget _buildCircle(int i) {
    // 3 states: completed (green check) / current (yellow number) / future (grey number)
    final isCompleted = i < current;
    final isCurrent = i == current;
    final bg = cancelled
        ? AppColors.neutral400
        : isCompleted
            ? AppColors.ctaGreen
            : isCurrent
                ? AppColors.highlight
                : AppColors.neutral300;
    final fg = isCurrent ? AppColors.neutral900 : AppColors.white;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: isCurrent
            ? Border.all(color: AppColors.neutral900, width: 1)
            : null,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Icons.check, color: AppColors.white, size: 18)
            : Text(
                '${i + 1}',
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

class _CodeCard extends StatelessWidget {
  final String code;
  final String taskId;
  const _CodeCard({required this.code, required this.taskId});

  String get _qrPayload => 'uniearn://verify/$taskId/$code';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s6),
      decoration: BoxDecoration(
        color: AppColors.highlight,
        borderRadius: Rad.br24,
        boxShadow: Elev.e2,
        border: Border.all(color: AppColors.neutral900, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.key, size: 18, color: AppColors.neutral900),
              SizedBox(width: Sp.s1),
              Text('完成暗號',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.neutral900,
                  )),
            ],
          ),
          const SizedBox(height: Sp.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final d in code.split(''))
                Container(
                  width: 56,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: Rad.br12,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    d,
                    style: textTheme.displayLarge?.copyWith(
                      fontSize: 40,
                      color: AppColors.neutral900,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Sp.s4),
          Center(
            child: Container(
              padding: const EdgeInsets.all(Sp.s3),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: Rad.br16,
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: _qrPayload,
                    version: QrVersions.auto,
                    size: 140,
                    backgroundColor: AppColors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.primary900,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.primary900,
                    ),
                  ),
                  const SizedBox(height: Sp.s1),
                  Text(
                    '獵人掃此 QR 或當面告知 4 碼',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.neutral900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sp.s3),
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: AppColors.neutral900, size: 18),
              const SizedBox(width: Sp.s1),
              Expanded(
                child: Text(
                  '請當面出示,切勿透過聊天傳送暗號',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.neutral900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                color: AppColors.neutral900,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已複製,請口頭告知')),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
