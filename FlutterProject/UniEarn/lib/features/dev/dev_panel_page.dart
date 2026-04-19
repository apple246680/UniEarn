import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/chats_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/onboarding_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/ue_top_nav.dart';

class DevPanelPage extends ConsumerWidget {
  const DevPanelPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: 'Demo 控制台',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          Container(
            padding: const EdgeInsets.all(Sp.s3),
            decoration: BoxDecoration(
              color: cs.secondaryContainer,
              borderRadius: Rad.br12,
            ),
            child: Row(
              children: [
                Icon(Icons.science_outlined, size: 18, color: cs.primary),
                const SizedBox(width: Sp.s2),
                Expanded(
                  child: Text(
                    '目前用戶 ${me.displayName}  ·  餘額 ${me.walletBalance.toStringAsFixed(0)} UC',
                    style: textTheme.bodySmall
                        ?.copyWith(color: cs.onSecondaryContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s6),
          _Section(
            title: '場景跳轉',
            icon: Icons.map_outlined,
            chips: [
              _Jump('首頁', Icons.home_outlined, '/home'),
              _Jump('別人發的任務 (接單)', Icons.call_received, '/tasks/t3'),
              _Jump('我接單待驗證', Icons.pin_outlined, '/tasks/t8/verify'),
              _Jump('我發布 · 顯示暗號', Icons.vpn_key_outlined,
                  '/tasks/t7/progress'),
              _Jump('待評價任務', Icons.star_outline, '/tasks/t9/rate'),
              _Jump('聊天對話', Icons.chat_bubble_outline, '/chats/t7'),
              _Jump('通知中心', Icons.notifications_none, '/notifications'),
              _Jump('入金', Icons.arrow_downward, '/wallet/deposit'),
              _Jump('出金', Icons.arrow_upward, '/wallet/withdraw'),
              _Jump('客服', Icons.support_agent, '/support'),
              _Jump('修改密碼', Icons.lock_reset, '/settings/password'),
              _Jump('編輯個人資訊', Icons.edit_note_outlined, '/profile/edit'),
              _Jump('統計圖表', Icons.insert_chart_outlined, '/stats'),
              _Jump('Onboarding', Icons.auto_awesome, '/onboarding'),
            ],
          ),
          _Section(
            title: '錢包操作',
            icon: Icons.savings_outlined,
            chips: [
              _Action('+1000 UC', Icons.add, () {
                ref.read(authProvider.notifier).adjustBalance(1000);
                _snack(context, '已加值 1000 UC');
              }),
              _Action('-500 UC', Icons.remove, () {
                ref.read(authProvider.notifier).adjustBalance(-500);
                _snack(context, '已扣款 500 UC');
              }),
              _Action('歸零餘額', Icons.restart_alt, () {
                final current =
                    ref.read(currentUserProvider).walletBalance;
                ref.read(authProvider.notifier).adjustBalance(-current);
                _snack(context, '餘額已歸零');
              }),
              _Action('送出假入金 500 UC', Icons.account_balance_outlined,
                  () {
                ref.read(walletProvider.notifier).deposit(
                      amount: 500,
                      method: 'Demo 測試',
                      userId: me.id,
                    );
                _snack(context, '已送出假入金 +500 UC');
              }),
              _Action('送出假出金 1500 UC', Icons.upload_outlined, () {
                ref.read(walletProvider.notifier).requestWithdraw(
                      amount: 1500,
                      bank: '測試銀行',
                      account: '1234567890',
                      userId: me.id,
                      fee: 30,
                    );
                _snack(context, '已送出假出金 -1500 UC');
              }),
            ],
          ),
          _Section(
            title: '認證狀態',
            icon: Icons.lock_outlined,
            chips: [
              _Action('登入 (AuthNotifier.login)', Icons.login, () {
                ref.read(authProvider.notifier).login();
                _snack(context, '已登入');
              }),
              _Action('登出 (AuthNotifier.logout)', Icons.logout, () {
                ref.read(authProvider.notifier).logout();
                _snack(context, '已登出 · 重啟可測試 Splash 跳轉');
              }),
              _Action('補一筆 WELCOME_BONUS tx', Icons.card_giftcard, () {
                ref.read(walletProvider.notifier).deposit(
                      amount: 50,
                      method: '補發體驗金',
                      userId: me.id,
                    );
                _snack(context, '已補發 50 UC');
              }),
              _Action('重設 Onboarding', Icons.replay, () {
                ref.read(onboardingCompletedProvider.notifier).reset();
                _snack(context, '下次進 Splash 會重新顯示 Onboarding');
              }),
              _Action('切換深色 / 淺色', Icons.dark_mode_outlined, () {
                ref.read(themeProvider.notifier).toggle();
                _snack(context, '主題已切換');
              }),
            ],
          ),
          _Section(
            title: '學生證審核',
            icon: Icons.badge_outlined,
            chips: [
              _Jump('開啟 審核中頁面', Icons.hourglass_top, '/pending-review'),
              _Action('設為「審核中」', Icons.hourglass_top, () {
                ref.read(authProvider.notifier).submitStudentId();
                _snack(context, '目前狀態 · 審核中');
              }),
              _Action('設為「已通過」', Icons.check_circle_outline, () {
                ref.read(authProvider.notifier).approveVerification();
                _snack(context, '目前狀態 · 已通過');
              }),
              _Action('設為「未通過」', Icons.cancel_outlined, () {
                ref
                    .read(authProvider.notifier)
                    .rejectVerification('照片模糊,請重新上傳');
                _snack(context, '目前狀態 · 未通過');
              }),
              _Action('重置為「未上傳」', Icons.restart_alt, () {
                ref.read(authProvider.notifier).resetVerification();
                _snack(context, '目前狀態 · 未上傳');
              }),
            ],
          ),
          _Section(
            title: '即時事件',
            icon: Icons.notifications_active_outlined,
            chips: [
              _Action('觸發假推播', Icons.campaign_outlined, () {
                ref.read(notificationsProvider.notifier).pushRandom();
                _snack(context, '已送出一則假通知');
              }),
              _Action('觸發假聊天回覆', Icons.reply_outlined, () {
                ref.read(chatsProvider.notifier).pushAutoReply();
                _snack(context, '對方已回一則訊息');
              }),
              _Action('全部通知標為已讀', Icons.done_all, () {
                ref.read(notificationsProvider.notifier).markAllRead();
                _snack(context, '通知已全部標為已讀');
              }),
            ],
          ),
          const SizedBox(height: Sp.s8),
          Text(
            '此頁僅供 Demo 測試,上線前可由路由表移除 /dev',
            style:
                textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Sp.s8),
        ],
      ),
    );
  }

  static void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_Chip> chips;
  const _Section({
    required this.title,
    required this.icon,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: Sp.s4),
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
              Icon(icon, size: 18, color: cs.primary),
              const SizedBox(width: Sp.s2),
              Text(title, style: textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: Sp.s3),
          Wrap(
            spacing: Sp.s2,
            runSpacing: Sp.s2,
            children: chips.map((c) => c.build(context)).toList(),
          ),
        ],
      ),
    );
  }
}

sealed class _Chip {
  Widget build(BuildContext context);
}

class _Jump extends _Chip {
  final String label;
  final IconData icon;
  final String route;
  _Jump(this.label, this.icon, this.route);

  @override
  Widget build(BuildContext context) {
    return _ChipShell(
      label: label,
      icon: icon,
      onTap: () => context.push(route),
    );
  }
}

class _Action extends _Chip {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  _Action(this.label, this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return _ChipShell(label: label, icon: icon, onTap: onTap);
  }
}

class _ChipShell extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _ChipShell({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: Rad.brPill,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s3,
          vertical: Sp.s2,
        ),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: Rad.brPill,
          border: Border.all(color: cs.primary, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: cs.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: cs.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

