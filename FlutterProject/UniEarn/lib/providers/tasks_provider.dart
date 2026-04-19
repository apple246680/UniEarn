import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_tasks.dart';
import '../models/task.dart';
import '../services/local_store.dart';
import 'auth_provider.dart';
import 'wallet_provider.dart';

/// Platform fee rules (applied to both publisher and hunter sides).
/// Publisher pays on top of reward; hunter pays off the payout.
/// Cancellation refunds the reward but NOT the fee.
const double kPlatformFeeRate = 0.10;
const double kPlatformFeeMin = 5;

double computePlatformFee(double reward) {
  final raw = (reward * kPlatformFeeRate).ceilToDouble();
  return raw < kPlatformFeeMin ? kPlatformFeeMin : raw;
}

class TasksNotifier extends Notifier<List<Task>> {
  @override
  List<Task> build() {
    final saved = LocalStore.readList(LocalStore.kTasks);
    if (saved != null) {
      try {
        return saved.map(Task.fromJson).toList();
      } catch (_) {
        // corrupt — fall through to seed
      }
    }
    final list = List<Task>.from(MockTasks.seed);
    _persist(list);
    return list;
  }

  void _persist(List<Task> list) {
    LocalStore.writeList(
      LocalStore.kTasks,
      list.map((t) => t.toJson()).toList(),
    );
  }

  void _commit(List<Task> next) {
    state = next;
    _persist(next);
  }

  Task? byId(String id) {
    try {
      return state.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Publisher creates a task. Locks escrow from their wallet.
  String createTask({
    required String publisherId,
    required String title,
    required TaskCategory category,
    required String location,
    required double reward,
    DateTime? deadline,
    String? description,
    bool isUrgent = false,
  }) {
    final id = 't_${DateTime.now().millisecondsSinceEpoch}';
    final task = Task(
      id: id,
      publisherId: publisherId,
      title: title,
      category: category,
      location: location,
      deadline: deadline,
      description: description,
      reward: reward,
      status: TaskStatus.pending,
      verificationCode: _randomCode(),
      isUrgent: isUrgent,
      createdAt: DateTime.now(),
    );
    _commit([task, ...state]);

    // Trigger escrow in wallet
    ref.read(walletProvider.notifier).escrowLock(
          taskId: id,
          amount: reward,
          description: '$title — 託管扣款',
          userId: publisherId,
        );
    ref.read(authProvider.notifier).adjustBalance(-reward);

    // Platform fee (publisher side) — charged on top of reward.
    final fee = computePlatformFee(reward);
    ref.read(walletProvider.notifier).chargeFee(
          taskId: id,
          amount: fee,
          userId: publisherId,
          description: '$title — 平台手續費 (發單)',
        );
    ref.read(authProvider.notifier).adjustBalance(-fee);

    return id;
  }

  /// Hunter accepts a PENDING task.
  bool acceptTask({required String taskId, required String hunterId}) {
    final idx = state.indexWhere((t) => t.id == taskId);
    if (idx < 0) return false;
    final t = state[idx];
    if (t.status != TaskStatus.pending) return false;
    final updated = t.copyWith(
      hunterId: hunterId,
      status: TaskStatus.inProgress,
      acceptedAt: DateTime.now(),
    );
    _commit([
      for (int i = 0; i < state.length; i++) i == idx ? updated : state[i],
    ]);
    return true;
  }

  /// Hunter undoes an accept within the Undo window. Reverts task to PENDING.
  /// Used by the 5-second SnackBar action after acceptTask.
  bool unacceptTask({required String taskId, required String hunterId}) {
    final idx = state.indexWhere((t) => t.id == taskId);
    if (idx < 0) return false;
    final t = state[idx];
    if (t.status != TaskStatus.inProgress) return false;
    if (t.hunterId != hunterId) return false;
    final updated = Task(
      id: t.id,
      publisherId: t.publisherId,
      title: t.title,
      category: t.category,
      location: t.location,
      deadline: t.deadline,
      description: t.description,
      reward: t.reward,
      status: TaskStatus.pending,
      verificationCode: t.verificationCode,
      isUrgent: t.isUrgent,
      createdAt: t.createdAt,
    );
    _commit([
      for (int i = 0; i < state.length; i++) i == idx ? updated : state[i],
    ]);
    return true;
  }

  /// Publisher cancels. Refunds escrow.
  bool cancelTask({required String taskId, required String actorId}) {
    final idx = state.indexWhere((t) => t.id == taskId);
    if (idx < 0) return false;
    final t = state[idx];
    if (t.publisherId != actorId) return false;
    if (t.status == TaskStatus.completed ||
        t.status == TaskStatus.cancelled) {
      return false;
    }
    final updated = t.copyWith(status: TaskStatus.cancelled);
    _commit([
      for (int i = 0; i < state.length; i++) i == idx ? updated : state[i],
    ]);

    ref.read(walletProvider.notifier).refund(
          taskId: taskId,
          amount: t.reward,
          description: '${t.title} — 任務退款',
          userId: actorId,
        );
    ref.read(authProvider.notifier).adjustBalance(t.reward);
    return true;
  }

  /// Hunter submits the 4-digit code. Returns true on success.
  bool verifyCode({required String taskId, required String code}) {
    final idx = state.indexWhere((t) => t.id == taskId);
    if (idx < 0) return false;
    final t = state[idx];
    if (t.status != TaskStatus.inProgress) return false;
    if (t.verificationCode != code) return false;

    final updated = t.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
    );
    _commit([
      for (int i = 0; i < state.length; i++) i == idx ? updated : state[i],
    ]);

    // Payout to hunter if hunter is current user
    final currentUserId = ref.read(currentUserProvider).id;
    if (t.hunterId == currentUserId) {
      ref.read(walletProvider.notifier).payout(
            taskId: taskId,
            amount: t.reward,
            description: '${t.title} — 接單收入',
            userId: currentUserId,
          );
      ref.read(authProvider.notifier).adjustBalance(t.reward);

      // Platform fee (hunter side) — deducted from payout.
      final fee = computePlatformFee(t.reward);
      ref.read(walletProvider.notifier).chargeFee(
            taskId: taskId,
            amount: fee,
            userId: currentUserId,
            description: '${t.title} — 平台手續費 (接單)',
          );
      ref.read(authProvider.notifier).adjustBalance(-fee);
    }
    return true;
  }

  String _randomCode() {
    final r = Random();
    return (r.nextInt(9000) + 1000).toString();
  }
}

final tasksProvider =
    NotifierProvider<TasksNotifier, List<Task>>(TasksNotifier.new);

/// PENDING tasks, newest first. Excludes tasks published by current user.
final pendingTasksProvider = Provider<List<Task>>((ref) {
  final me = ref.watch(currentUserProvider);
  final list = ref
      .watch(tasksProvider)
      .where((t) =>
          t.status == TaskStatus.pending && t.publisherId != me.id)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
});

final publishedByMeProvider = Provider<List<Task>>((ref) {
  final me = ref.watch(currentUserProvider);
  final list = ref
      .watch(tasksProvider)
      .where((t) => t.publisherId == me.id)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
});

final acceptedByMeProvider = Provider<List<Task>>((ref) {
  final me = ref.watch(currentUserProvider);
  final list = ref
      .watch(tasksProvider)
      .where((t) => t.hunterId == me.id)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
});

final taskByIdProvider = Provider.family<Task?, String>((ref, id) {
  final tasks = ref.watch(tasksProvider);
  try {
    return tasks.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
});
