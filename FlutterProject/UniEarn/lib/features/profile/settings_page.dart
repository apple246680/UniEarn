import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/ue_modal.dart';
import '../../widgets/ue_top_nav.dart';


class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _pushEnabled = true;
  bool _chatEnabled = true;
  bool _taskEnabled = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '設定',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s2),
            child: Text('帳號',
                style: textTheme.labelLarge
                    ?.copyWith(color: AppColors.textMuted)),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('修改密碼'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/password'),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s2),
            child: Text('通知',
                style: textTheme.labelLarge
                    ?.copyWith(color: AppColors.textMuted)),
          ),
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('推播通知'),
            subtitle: const Text('接收新任務、接單、完成通知'),
            value: _pushEnabled,
            onChanged: (v) => setState(() => _pushEnabled = v),
          ),
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.chat_bubble_outline),
            title: const Text('聊天通知'),
            subtitle: const Text('收到新訊息時通知'),
            value: _chatEnabled,
            onChanged: _pushEnabled
                ? (v) => setState(() => _chatEnabled = v)
                : null,
          ),
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.assignment_outlined),
            title: const Text('任務進度通知'),
            subtitle: const Text('接單、完成、評價提醒'),
            value: _taskEnabled,
            onChanged: _pushEnabled
                ? (v) => setState(() => _taskEnabled = v)
                : null,
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s2),
            child: Text('外觀',
                style: textTheme.labelLarge
                    ?.copyWith(color: AppColors.textMuted)),
          ),
          _ThemeTile(),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s2),
            child: Text('客服',
                style: textTheme.labelLarge
                    ?.copyWith(color: AppColors.textMuted)),
          ),
          ListTile(
            leading: const Icon(Icons.support_agent),
            title: const Text('聯絡客服'),
            subtitle: const Text('常見問題 + 問題回報'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/support'),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s2),
            child: Text('關於',
                style: textTheme.labelLarge
                    ?.copyWith(color: AppColors.textMuted)),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('版本'),
            trailing: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('服務條款'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => UeModal.info(
              context: context,
              title: '服務條款',
              body: 'Demo 版本,未載入完整條款。',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('隱私政策'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => UeModal.info(
              context: context,
              title: '隱私政策',
              body: 'Demo 版本,未載入完整政策。',
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: Sp.s4),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('登出',
                style: TextStyle(color: AppColors.error)),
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
          const SizedBox(height: Sp.s12),
        ],
      ),
    );
  }
}

class _ThemeTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeProvider);
    final label = switch (mode) {
      ThemeMode.system => '跟隨系統',
      ThemeMode.light => '淺色',
      ThemeMode.dark => '深色',
    };
    final icon = switch (mode) {
      ThemeMode.system => Icons.auto_mode,
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
    };
    return ListTile(
      leading: Icon(icon),
      title: const Text('主題'),
      subtitle: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _pickMode(context, ref, mode),
    );
  }

  void _pickMode(BuildContext context, WidgetRef ref, ThemeMode current) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final m in ThemeMode.values)
              ListTile(
                leading: Icon(switch (m) {
                  ThemeMode.system => Icons.auto_mode,
                  ThemeMode.light => Icons.light_mode_outlined,
                  ThemeMode.dark => Icons.dark_mode_outlined,
                }),
                title: Text(switch (m) {
                  ThemeMode.system => '跟隨系統',
                  ThemeMode.light => '淺色',
                  ThemeMode.dark => '深色',
                }),
                trailing: m == current
                    ? const Icon(Icons.check, color: AppColors.ctaGreen)
                    : null,
                onTap: () {
                  ref.read(themeProvider.notifier).set(m);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}
