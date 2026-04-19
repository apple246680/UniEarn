import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/mock/mock_users.dart';
import '../../providers/chats_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/ue_top_nav.dart';

class ChatListPage extends ConsumerStatefulWidget {
  const ChatListPage({super.key});

  @override
  ConsumerState<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends ConsumerState<ChatListPage> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(chatRoomsProvider);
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
    } else if (rooms.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.6,
            child: EmptyState(
              icon: Icons.chat_bubble_outline,
              title: '還沒有對話',
              body: '去任務大廳找一筆任務聊聊吧',
              actionLabel: '前往任務大廳',
              onAction: () => context.go('/home'),
            ),
          ),
        ],
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, Sp.s2, 0, Sp.s12),
        itemCount: rooms.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final room = rooms[i];
          final other = MockUsers.byId(room.otherUserId);
          final task = ref.watch(taskByIdProvider(room.taskId));
          final time =
              DateFormat('HH:mm').format(room.lastMessage.createdAt);

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.accent200,
              child: Text(
                other.displayName.characters.first,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primary700,
                ),
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(other.displayName,
                      style: textTheme.titleMedium),
                ),
                Text(time, style: textTheme.labelSmall),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (task != null)
                  Text(
                    task.title,
                    style: textTheme.labelSmall
                        ?.copyWith(color: AppColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        room.lastMessage.content,
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (room.unreadCount > 0)
                      Container(
                        margin: const EdgeInsets.only(left: Sp.s2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${room.unreadCount}',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            onTap: () => context.push('/chats/${room.taskId}'),
          );
        },
      );
    }

    return Scaffold(
      appBar: const UeTopNav(),
      body: RefreshIndicator(
        color: AppColors.primary700,
        onRefresh: _refresh,
        child: body,
      ),
    );
  }
}
