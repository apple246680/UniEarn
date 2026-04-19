import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_messages.dart';
import '../models/message.dart';
import '../services/image_store.dart';
import 'auth_provider.dart';

/// Summary of a chat room (grouped by task).
class ChatRoomSummary {
  final String taskId;
  final String otherUserId;
  final Message lastMessage;
  final int unreadCount;

  const ChatRoomSummary({
    required this.taskId,
    required this.otherUserId,
    required this.lastMessage,
    required this.unreadCount,
  });
}

class ChatsNotifier extends Notifier<List<Message>> {
  Timer? _pushTimer;
  final Set<String> _readIds = <String>{};

  @override
  List<Message> build() {
    final initial = List<Message>.from(MockMessages.seed)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    // Treat all non-user messages older than 1h ago as already read.
    final me = ref.read(currentUserProvider).id;
    final cutoff = DateTime.now().subtract(const Duration(hours: 1));
    for (final m in initial) {
      if (m.senderId == me || m.createdAt.isBefore(cutoff)) {
        _readIds.add(m.id);
      }
    }

    _startPushTimer();
    ref.onDispose(() {
      _pushTimer?.cancel();
    });

    return initial;
  }

  void _startPushTimer() {
    _pushTimer?.cancel();
    _pushTimer = Timer.periodic(const Duration(seconds: 8), (_) => _pushOne());
  }

  void pushAutoReply() => _pushOne();

  void _pushOne() {
    final me = ref.read(currentUserProvider).id;
    if (state.isEmpty) return;

    // Find an existing conversation partner
    final latestByTask = <String, Message>{};
    for (final m in state) {
      latestByTask[m.taskId] = m;
    }
    if (latestByTask.isEmpty) return;

    // Find a task whose latest message came FROM me so it's the other side's turn.
    final candidates = latestByTask.values
        .where((m) => m.senderId == me)
        .toList();
    if (candidates.isEmpty) return;

    final base = candidates.first;
    final replies = [
      '好的，收到！',
      '我快到了。',
      '待會見。',
      '謝謝你幫忙。',
      '再更新進度給你。',
    ];
    final index = state.length % replies.length;
    final reply = Message(
      id: 'm_auto_${DateTime.now().millisecondsSinceEpoch}',
      taskId: base.taskId,
      senderId: base.receiverId,
      receiverId: base.senderId,
      content: replies[index],
      type: MessageType.text,
      createdAt: DateTime.now(),
    );
    state = [...state, reply];
  }

  bool isRead(Message m) => _readIds.contains(m.id);

  void markTaskRead(String taskId) {
    for (final m in state) {
      if (m.taskId == taskId) _readIds.add(m.id);
    }
    // Touch state so selectors recompute.
    state = List.from(state);
  }

  void sendText({
    required String taskId,
    required String senderId,
    required String receiverId,
    required String text,
  }) {
    final m = Message(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      taskId: taskId,
      senderId: senderId,
      receiverId: receiverId,
      content: text,
      type: MessageType.text,
      createdAt: DateTime.now(),
    );
    _readIds.add(m.id);
    state = [...state, m];
  }

  void sendImage({
    required String taskId,
    required String senderId,
    required String receiverId,
    Uint8List? bytes,
  }) {
    final id = 'm_${DateTime.now().millisecondsSinceEpoch}';
    String? imageUrl;
    if (bytes != null) {
      final key = 'message_$id';
      ImageStore.put(key, bytes);
      imageUrl = ImageStore.urlFor(key);
    }
    final m = Message(
      id: id,
      taskId: taskId,
      senderId: senderId,
      receiverId: receiverId,
      content: '圖片',
      type: MessageType.image,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
    _readIds.add(m.id);
    state = [...state, m];
  }
}

final chatsProvider =
    NotifierProvider<ChatsNotifier, List<Message>>(ChatsNotifier.new);

/// Chat rooms sorted by most-recent message.
final chatRoomsProvider = Provider<List<ChatRoomSummary>>((ref) {
  final messages = ref.watch(chatsProvider);
  final notifier = ref.watch(chatsProvider.notifier);
  final meId = ref.watch(currentUserProvider).id;

  final byTask = <String, List<Message>>{};
  for (final m in messages) {
    byTask.putIfAbsent(m.taskId, () => []).add(m);
  }

  final rooms = <ChatRoomSummary>[];
  for (final entry in byTask.entries) {
    final list = entry.value..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final last = list.last;
    final otherId = list.first.senderId == meId
        ? list.first.receiverId
        : list.first.senderId;
    final unread = list
        .where((m) => m.senderId != meId && !notifier.isRead(m))
        .length;
    rooms.add(ChatRoomSummary(
      taskId: entry.key,
      otherUserId: otherId,
      lastMessage: last,
      unreadCount: unread,
    ));
  }

  rooms.sort(
    (a, b) => b.lastMessage.createdAt.compareTo(a.lastMessage.createdAt),
  );
  return rooms;
});

final messagesForTaskProvider =
    Provider.family<List<Message>, String>((ref, taskId) {
  final all = ref.watch(chatsProvider);
  return all.where((m) => m.taskId == taskId).toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
});

final totalUnreadChatsProvider = Provider<int>((ref) {
  return ref
      .watch(chatRoomsProvider)
      .fold<int>(0, (sum, r) => sum + r.unreadCount);
});
