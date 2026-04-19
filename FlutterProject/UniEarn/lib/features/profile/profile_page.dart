import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/ue_avatar.dart';
import '../../widgets/ue_modal.dart';
import '../../widgets/ue_top_nav.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const UeTopNav(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s12),
        children: [
          Container(
            padding: const EdgeInsets.all(Sp.s4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary700, AppColors.primary500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: Rad.br24,
              boxShadow: Elev.e2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UeAvatar(
                      url: me.avatarUrl,
                      fallbackText: me.displayName,
                      radius: 32,
                    ),
                    const SizedBox(width: Sp.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(me.displayName,
                              style: textTheme.headlineMedium
                                  ?.copyWith(color: AppColors.white)),
                          Text(
                            '@${me.username}',
                            style: textTheme.bodySmall
                                ?.copyWith(color: AppColors.accent300),
                          ),
                          const SizedBox(height: Sp.s1),
                          Text(me.university,
                              style: textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.white)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.s3),
                Row(
                  children: [
                    StarRating(value: me.rating, size: 18),
                    const SizedBox(width: Sp.s2),
                    Text(
                      '${me.rating.toStringAsFixed(1)}  (${me.ratingCount} 則評價)',
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s4),
          Row(
            children: [
              _Stat(
                  label: '已完成任務',
                  value: '${me.completedCount}',
                  icon: Icons.check_circle_outline),
              _Stat(
                  label: '已發布任務',
                  value: '${me.publishedCount}',
                  icon: Icons.assignment_outlined),
              _Stat(
                  label: '累積收入',
                  value: '${me.totalEarned.toStringAsFixed(0)} UC',
                  icon: Icons.savings_outlined),
            ],
          ),
          const SizedBox(height: Sp.s6),
          _MenuTile(
            icon: Icons.edit_note_outlined,
            title: '個人資訊',
            subtitle: '編輯暱稱、學校、自我介紹',
            onTap: () => context.push('/profile/edit'),
          ),
          _MenuTile(
            icon: Icons.assignment_outlined,
            title: '我的任務',
            subtitle: '追蹤發布與接單狀態',
            onTap: () => context.go('/my-tasks'),
          ),
          _MenuTile(
            icon: Icons.notifications_none,
            title: '通知中心',
            subtitle: '任務、聊天與系統通知',
            onTap: () => context.push('/notifications'),
          ),
          _MenuTile(
            icon: Icons.settings_outlined,
            title: '設定',
            subtitle: '密碼、通知、關於',
            onTap: () => context.push('/settings'),
          ),
          _MenuTile(
            icon: Icons.science_outlined,
            title: 'Demo 控制台',
            subtitle: '場景跳轉、錢包操作、觸發事件',
            onTap: () => context.push('/dev'),
          ),
          _MenuTile(
            icon: Icons.info_outline,
            title: '關於 UniEarn',
            subtitle: 'v1.0.0 · 校園互助,順路就賺',
            onTap: () => UeModal.info(
              context: context,
              title: '關於 UniEarn',
              body: 'UniEarn 是校園微型勞務媒合平台 MVP Demo,版本 1.0.0。',
            ),
          ),
          const SizedBox(height: Sp.s4),
          _MenuTile(
            icon: Icons.logout,
            title: '登出',
            subtitle: '登出目前帳號',
            destructive: true,
            onTap: () async {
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
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _Stat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(Sp.s3),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: Rad.br12,
          border: Border.all(color: cs.outline),
        ),
        child: Column(
          children: [
            Icon(icon, color: cs.primary, size: 20),
            const SizedBox(height: Sp.s1),
            Text(value,
                style: textTheme.titleMedium?.copyWith(color: cs.primary)),
            Text(label, style: textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = destructive ? AppColors.error : cs.onSurface;
    return Card(
      margin: const EdgeInsets.only(bottom: Sp.s2),
      elevation: 0,
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: Rad.br12,
        side: BorderSide(color: cs.outline),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: TextStyle(color: color)),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.chevron_right, color: color),
        onTap: onTap,
      ),
    );
  }
}
