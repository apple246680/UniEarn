import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/app_notification.dart';
import '../../providers/notifications_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/ue_top_nav.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    Widget body;
    if (_refreshing) {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, Sp.s2, 0, Sp.s12),
        itemCount: 6,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, _) => const SkeletonListTile(),
      );
    } else if (items.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.6,
            child: const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: '目前沒有通知',
              body: '有新消息會即時通知你',
            ),
          ),
        ],
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, Sp.s2, 0, Sp.s12),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final n = items[i];
          return Dismissible(
            key: ValueKey(n.id),
            background: const _SwipeBg(
              color: AppColors.success,
              icon: Icons.mark_email_read,
              label: '標記已讀',
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: const _SwipeBg(
              color: AppColors.error,
              icon: Icons.delete_outline,
              label: '刪除',
              alignment: Alignment.centerRight,
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                if (!n.isRead) notifier.markRead(n.id);
                return false;
              }
              return true;
            },
            onDismissed: (_) {
              notifier.remove(n.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('已刪除一則通知'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: n.type.color.withValues(alpha: 0.12),
                  borderRadius: Rad.br8,
                ),
                alignment: Alignment.center,
                child: Icon(n.type.icon, color: n.type.color, size: 20),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(n.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight:
                              n.isRead ? FontWeight.w500 : FontWeight.w700,
                        )),
                  ),
                  if (!n.isRead)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.body, style: textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('yyyy/MM/dd HH:mm:ss').format(n.createdAt),
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              isThreeLine: true,
              onTap: () => _open(context, notifier, n),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: UeTopNav(
        showLogo: false,
        showBack: true,
        title: '通知中心',
        showBell: false,
        showWallet: false,
        trailing: [
          TextButton(
            onPressed: items.any((n) => !n.isRead) ? notifier.markAllRead : null,
            child: const Text('全部已讀'),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary700,
        onRefresh: _refresh,
        child: body,
      ),
    );
  }

  void _open(BuildContext context, NotificationsNotifier notifier,
      AppNotification n) {
    notifier.markRead(n.id);
    switch (n.type) {
      case NotificationType.taskAccepted:
        if (n.taskId != null) context.push('/tasks/${n.taskId}/progress');
        break;
      case NotificationType.taskCompleted:
      case NotificationType.cancelled:
        if (n.taskId != null) context.push('/tasks/${n.taskId}');
        break;
      case NotificationType.chat:
        if (n.taskId != null) context.push('/chats/${n.taskId}');
        break;
      case NotificationType.rating:
        if (n.taskId != null) context.push('/tasks/${n.taskId}/rate');
        break;
      case NotificationType.system:
        break;
    }
  }
}

class _SwipeBg extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final Alignment alignment;
  const _SwipeBg({
    required this.color,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: Sp.s6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.white),
          const SizedBox(width: Sp.s2),
          Text(label,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              )),
        ],
      ),
    );
  }
}
