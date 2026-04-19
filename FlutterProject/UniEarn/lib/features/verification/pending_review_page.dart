import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../services/image_store.dart';
import '../../services/ue_image_picker.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/ue_modal.dart';

class PendingReviewPage extends ConsumerWidget {
  const PendingReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;
    final status = me.verificationStatus;
    final isRejected = status == VerificationStatus.rejected;

    return Scaffold(
      backgroundColor: AppColors.neutral100,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Sp.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Sp.s6),
              Container(
                padding: const EdgeInsets.all(Sp.s6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isRejected
                        ? const [AppColors.error, Color(0xFFFF6B6B)]
                        : const [
                            AppColors.primary700,
                            AppColors.primary500,
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: Rad.br24,
                  boxShadow: Elev.e2,
                ),
                child: Column(
                  children: [
                    Icon(
                      isRejected
                          ? Icons.cancel_outlined
                          : Icons.hourglass_top,
                      color: AppColors.white,
                      size: 56,
                    ),
                    const SizedBox(height: Sp.s3),
                    Text(
                      isRejected ? '學生證審核未通過' : '學生證審核中',
                      style: textTheme.headlineMedium
                          ?.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: Sp.s2),
                    Text(
                      isRejected
                          ? '請依下方原因重新上傳後再送審'
                          : '通常 1 個工作日內完成,完成後可開始使用',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.white.withValues(alpha: 0.9)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s4),
              if (me.studentIdUrl != null &&
                  ImageStore.get(me.studentIdUrl!) != null) ...[
                ClipRRect(
                  borderRadius: Rad.br16,
                  child: Image.memory(
                    ImageStore.get(me.studentIdUrl!)!,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: Sp.s3),
              ],
              Container(
                padding: const EdgeInsets.all(Sp.s4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: Rad.br16,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  boxShadow: Elev.e1,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row(context, '帳號', '@${me.username}'),
                    const Divider(height: Sp.s4),
                    _row(context, '姓名', me.realName ?? me.displayName),
                    const Divider(height: Sp.s4),
                    _row(context, '學校', me.university),
                    const Divider(height: Sp.s4),
                    _row(
                      context,
                      '狀態',
                      status.label,
                      valueColor: _statusColor(status),
                    ),
                    if (me.studentIdSubmittedAt != null) ...[
                      const Divider(height: Sp.s4),
                      _row(
                        context,
                        '送審時間',
                        DateFormat('yyyy/MM/dd HH:mm:ss')
                            .format(me.studentIdSubmittedAt!),
                      ),
                    ],
                    if (me.verificationNote != null) ...[
                      const SizedBox(height: Sp.s3),
                      Container(
                        padding: const EdgeInsets.all(Sp.s3),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.08),
                          borderRadius: Rad.br12,
                          border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: AppColors.error, size: 18),
                            const SizedBox(width: Sp.s2),
                            Expanded(
                              child: Text(
                                me.verificationNote!,
                                style: textTheme.bodySmall
                                    ?.copyWith(color: AppColors.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Sp.s4),
              Container(
                padding: const EdgeInsets.all(Sp.s3),
                decoration: BoxDecoration(
                  color: AppColors.accent200,
                  borderRadius: Rad.br12,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined,
                        size: 18, color: AppColors.primary700),
                    const SizedBox(width: Sp.s2),
                    Expanded(
                      child: Text(
                        '為保障校園社群安全,完成學生證審核後才可發布/接任務',
                        style: textTheme.bodySmall
                            ?.copyWith(color: AppColors.primary900),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (isRejected) ...[
                PrimaryButton(
                  label: '重新上傳學生證',
                  icon: Icons.upload_file,
                  onPressed: () => _openReupload(context, ref),
                ),
                const SizedBox(height: Sp.s2),
              ] else
                PrimaryButton(
                  label: '模擬審核通過 (Demo)',
                  icon: Icons.check_circle_outline,
                  background: AppColors.success,
                  onPressed: () {
                    ref.read(authProvider.notifier).approveVerification();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('審核已通過')),
                    );
                    context.go('/home');
                  },
                ),
              const SizedBox(height: Sp.s2),
              SecondaryButton(
                label: '登出',
                icon: Icons.logout,
                expanded: true,
                onPressed: () async {
                  final ok = await UeModal.confirm(
                    context: context,
                    title: '登出',
                    body: '確定要登出嗎?',
                    confirmLabel: '登出',
                    destructive: true,
                  );
                  if (ok && context.mounted) {
                    ref.read(authProvider.notifier).logout();
                    context.go('/login');
                  }
                },
              ),
              const SizedBox(height: Sp.s4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label,
              style: textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMuted)),
        ),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyMedium?.copyWith(color: valueColor),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Color _statusColor(VerificationStatus s) {
    switch (s) {
      case VerificationStatus.approved:
        return AppColors.success;
      case VerificationStatus.pending:
        return AppColors.primary700;
      case VerificationStatus.rejected:
        return AppColors.error;
      case VerificationStatus.notSubmitted:
        return AppColors.textMuted;
    }
  }

  Future<void> _openReupload(BuildContext context, WidgetRef ref) async {
    final bytes = await UeImagePicker.showPickerSheet(
      context,
      maxWidth: 1600,
      quality: 80,
    );
    if (bytes == null || !context.mounted) return;
    final me = ref.read(currentUserProvider);
    final key = 'studentId_${me.id}';
    ImageStore.put(key, bytes);
    ref
        .read(authProvider.notifier)
        .submitStudentId(url: ImageStore.urlFor(key));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已重新送審,通常 1 個工作日內完成')),
    );
  }
}
