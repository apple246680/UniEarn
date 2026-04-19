import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'uc_badge.dart';

class UeTopNav extends ConsumerWidget implements PreferredSizeWidget {
  final bool showLogo;
  final String? title;
  final List<Widget>? trailing;
  final bool showBack;
  final bool showBell;
  final bool showWallet;
  final VoidCallback? onBack;

  const UeTopNav({
    super.key,
    this.showLogo = true,
    this.title,
    this.trailing,
    this.showBack = false,
    this.showBell = true,
    this.showWallet = true,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);

    final cs = Theme.of(context).colorScheme;
    return Container(
      color: cs.surface,
      padding: EdgeInsets.only(
        top: MediaQuery.viewPaddingOf(context).top,
        left: Sp.s4,
        right: Sp.s4,
      ),
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: cs.outline, width: 1),
          ),
        ),
        child: Row(
          children: [
            if (showBack)
              IconButton(
                icon: Icon(Icons.arrow_back, color: cs.onSurface),
                onPressed: onBack ?? () => context.pop(),
              )
            else if (showLogo)
              Image.asset(
                'assets/logo/logo_transparent.png',
                height: 36,
                fit: BoxFit.contain,
              ),
            if (title != null) ...[
              const SizedBox(width: Sp.s3),
              Expanded(
                child: Text(
                  title!,
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ] else
              const Spacer(),
            if (trailing != null) ...trailing!,
            if (showBell) ...[
              const SizedBox(width: Sp.s2),
              _BellButton(
                unread: unread,
                onTap: () => context.push('/notifications'),
              ),
            ],
            if (showWallet) ...[
              const SizedBox(width: Sp.s2),
              UcBadge(
                balance: me.walletBalance,
                onTap: () => context.go('/wallet'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  final int unread;
  final VoidCallback onTap;

  const _BellButton({required this.unread, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          color: cs.onSurface,
          onPressed: onTap,
        ),
        if (unread > 0)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
                border: Border.all(color: cs.surface, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
