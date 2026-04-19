import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_notifications.dart';
import '../models/app_notification.dart';
import '../services/local_push.dart';
import '../services/local_store.dart';
import 'auth_provider.dart';

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  Timer? _pushTimer;
  final Random _rng = Random();

  @override
  List<AppNotification> build() {
    final saved = LocalStore.readList(LocalStore.kNotifications);
    List<AppNotification> list;
    if (saved != null) {
      try {
        list = saved.map(AppNotification.fromJson).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (_) {
        list = List<AppNotification>.from(MockNotifications.seed)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _persist(list);
      }
    } else {
      list = List<AppNotification>.from(MockNotifications.seed)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _persist(list);
    }

    _startPushTimer();
    ref.onDispose(() => _pushTimer?.cancel());

    return list;
  }

  void _persist(List<AppNotification> list) {
    LocalStore.writeList(
      LocalStore.kNotifications,
      list.map((n) => n.toJson()).toList(),
    );
  }

  void _startPushTimer() {
    _pushTimer?.cancel();
    _pushTimer = Timer.periodic(
      const Duration(seconds: 45),
      (_) => _pushRandom(),
    );
  }

  void pushRandom() => _pushRandom();

  void _pushRandom() {
    final me = ref.read(currentUserProvider).id;
    final templates = [
      (
        NotificationType.system,
        '每日任務推薦',
        '今天有 3 筆順路任務可以快速接',
        null,
      ),
      (
        NotificationType.chat,
        '訊息提醒',
        '你有新的對話訊息未讀',
        null,
      ),
      (
        NotificationType.taskAccepted,
        '任務被接單',
        '你發布的任務有新獵人接單',
        null,
      ),
    ];
    final (type, title, body, taskId) = templates[_rng.nextInt(templates.length)];

    final n = AppNotification(
      id: 'n_auto_${DateTime.now().millisecondsSinceEpoch}',
      userId: me,
      type: type,
      title: title,
      body: body,
      taskId: taskId,
      isRead: false,
      createdAt: DateTime.now(),
    );
    state = [n, ...state];
    _persist(state);
    // Fire OS-level notification (no-op on web).
    LocalPush.show(title: n.title, body: n.body, payload: n.id);
  }

  void markRead(String id) {
    state = [
      for (final n in state) n.id == id ? n.copyWith(isRead: true) : n,
    ];
    _persist(state);
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
    _persist(state);
  }

  void remove(String id) {
    state = state.where((n) => n.id != id).toList();
    _persist(state);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
