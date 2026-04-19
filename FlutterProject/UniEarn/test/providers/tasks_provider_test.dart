import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/data/mock/mock_users.dart';
import 'package:uniearn/models/task.dart';
import 'package:uniearn/models/transaction.dart';
import 'package:uniearn/providers/auth_provider.dart';
import 'package:uniearn/providers/tasks_provider.dart';
import 'package:uniearn/providers/wallet_provider.dart';

ProviderContainer _container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

/// Pick a PENDING task from the seed where publisher != me.
Task _pendingSeedFor(ProviderContainer c) {
  return c
      .read(tasksProvider)
      .firstWhere((t) =>
          t.status == TaskStatus.pending && t.publisherId != MockUsers.me.id);
}

void main() {
  group('TasksNotifier — createTask', () {
    test(
        'creates PENDING task, escrows UC, charges publisher fee, deducts balance',
        () {
      final c = _container();
      final startBalance = c.read(authProvider)!.walletBalance;
      final startCount = c.read(tasksProvider).length;

      final id = c.read(tasksProvider.notifier).createTask(
            publisherId: MockUsers.me.id,
            title: '幫買珍奶',
            category: TaskCategory.errand,
            location: '女二舍',
            reward: 40,
          );

      final task = c.read(taskByIdProvider(id));
      expect(task, isNotNull);
      expect(task!.status, TaskStatus.pending);
      expect(task.verificationCode.length, 4);
      expect(c.read(tasksProvider).length, startCount + 1);

      final escrow = c
          .read(walletProvider)
          .firstWhere((t) => t.taskId == id && t.type == TransactionType.escrowLock);
      expect(escrow.amount, 40);

      // Platform fee tx also exists for publisher. reward 40 → fee floor 5.
      final fee = c.read(walletProvider).firstWhere(
          (t) => t.taskId == id && t.type == TransactionType.platformFee);
      expect(fee.amount, 5);
      expect(fee.description, contains('發單'));

      // Balance deducted by reward + fee.
      expect(c.read(authProvider)!.walletBalance, startBalance - 40 - 5);
    });

    test('fee follows max(reward * 10%, 5 UC) floor', () {
      expect(computePlatformFee(10), 5);
      expect(computePlatformFee(40), 5);
      expect(computePlatformFee(50), 5);
      expect(computePlatformFee(100), 10);
      expect(computePlatformFee(235), 24); // ceil(23.5) = 24
    });
  });

  group('TasksNotifier — acceptTask / unacceptTask', () {
    test('hunter accepts PENDING → IN_PROGRESS with hunterId set', () {
      final c = _container();
      final target = _pendingSeedFor(c);

      final ok = c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );

      expect(ok, true);
      final after = c.read(taskByIdProvider(target.id))!;
      expect(after.status, TaskStatus.inProgress);
      expect(after.hunterId, MockUsers.me.id);
      expect(after.acceptedAt, isNotNull);
    });

    test('accept fails for non-PENDING task', () {
      final c = _container();
      final target = _pendingSeedFor(c);
      c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );
      // Second call on the same task should fail.
      final ok = c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: 'u_1',
          );
      expect(ok, false);
      expect(c.read(taskByIdProvider(target.id))!.hunterId, MockUsers.me.id);
    });

    test('unacceptTask reverts IN_PROGRESS back to PENDING', () {
      final c = _container();
      final target = _pendingSeedFor(c);
      c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );

      final ok = c.read(tasksProvider.notifier).unacceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );
      expect(ok, true);

      final after = c.read(taskByIdProvider(target.id))!;
      expect(after.status, TaskStatus.pending);
      expect(after.hunterId, isNull);
    });

    test('unacceptTask fails when hunterId mismatches', () {
      final c = _container();
      final target = _pendingSeedFor(c);
      c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );
      final ok = c.read(tasksProvider.notifier).unacceptTask(
            taskId: target.id,
            hunterId: 'u_999',
          );
      expect(ok, false);
    });
  });

  group('TasksNotifier — cancelTask', () {
    test('publisher cancel refunds reward only; fee is NOT refunded', () {
      final c = _container();
      final startBalance = c.read(authProvider)!.walletBalance;

      final taskId = c.read(tasksProvider.notifier).createTask(
            publisherId: MockUsers.me.id,
            title: '搬包裹',
            category: TaskCategory.lifehack,
            location: '男一舍',
            reward: 50,
          );
      final afterCreateBalance = c.read(authProvider)!.walletBalance;
      // reward 50 → fee 5; balance dropped by 55.
      expect(afterCreateBalance, startBalance - 55);

      final ok = c.read(tasksProvider.notifier).cancelTask(
            taskId: taskId,
            actorId: MockUsers.me.id,
          );
      expect(ok, true);

      final task = c.read(taskByIdProvider(taskId))!;
      expect(task.status, TaskStatus.cancelled);

      final refund = c
          .read(walletProvider)
          .firstWhere((t) => t.taskId == taskId && t.type == TransactionType.refund);
      expect(refund.amount, 50);

      // Only ONE platformFee tx for this task (no fee refund on cancel).
      final feeCount = c
          .read(walletProvider)
          .where((t) =>
              t.taskId == taskId && t.type == TransactionType.platformFee)
          .length;
      expect(feeCount, 1);

      // Balance = start - fee. 50 refunded, 5 fee gone.
      expect(c.read(authProvider)!.walletBalance, startBalance - 5);
    });

    test('non-publisher cannot cancel', () {
      final c = _container();
      final taskId = c.read(tasksProvider.notifier).createTask(
            publisherId: MockUsers.me.id,
            title: 'T',
            category: TaskCategory.other,
            location: 'X',
            reward: 10,
          );
      final ok = c.read(tasksProvider.notifier).cancelTask(
            taskId: taskId,
            actorId: 'u_1',
          );
      expect(ok, false);
      expect(c.read(taskByIdProvider(taskId))!.status, TaskStatus.pending);
    });
  });

  group('TasksNotifier — verifyCode', () {
    test('correct code completes task, pays hunter net of platform fee', () {
      final c = _container();
      final target = _pendingSeedFor(c);

      c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );
      final balanceBefore = c.read(authProvider)!.walletBalance;

      final ok = c.read(tasksProvider.notifier).verifyCode(
            taskId: target.id,
            code: target.verificationCode,
          );
      expect(ok, true);

      final after = c.read(taskByIdProvider(target.id))!;
      expect(after.status, TaskStatus.completed);
      expect(after.completedAt, isNotNull);

      final payout = c
          .read(walletProvider)
          .firstWhere((t) => t.taskId == target.id && t.type == TransactionType.payout);
      expect(payout.amount, target.reward);

      // Hunter-side fee exists and reduces net receipt.
      final fee = computePlatformFee(target.reward);
      final hunterFee = c.read(walletProvider).firstWhere(
          (t) =>
              t.taskId == target.id &&
              t.type == TransactionType.platformFee &&
              t.description.contains('接單'));
      expect(hunterFee.amount, fee);

      expect(c.read(authProvider)!.walletBalance,
          balanceBefore + target.reward - fee);
    });

    test('wrong code rejects and keeps IN_PROGRESS', () {
      final c = _container();
      final target = _pendingSeedFor(c);
      c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );

      final ok = c.read(tasksProvider.notifier).verifyCode(
            taskId: target.id,
            code: '0000',
          );
      expect(ok, false);
      expect(c.read(taskByIdProvider(target.id))!.status,
          TaskStatus.inProgress);
    });
  });

  group('Derived providers', () {
    test('pendingTasksProvider excludes tasks published by me', () {
      final c = _container();
      final list = c.read(pendingTasksProvider);
      expect(
        list.every((t) => t.publisherId != MockUsers.me.id),
        true,
      );
    });

    test('publishedByMeProvider only returns my tasks', () {
      final c = _container();
      c.read(tasksProvider.notifier).createTask(
            publisherId: MockUsers.me.id,
            title: '我發的',
            category: TaskCategory.other,
            location: 'X',
            reward: 10,
          );
      final list = c.read(publishedByMeProvider);
      expect(list, isNotEmpty);
      expect(list.every((t) => t.publisherId == MockUsers.me.id), true);
    });

    test('acceptedByMeProvider reflects tasks I accepted', () {
      final c = _container();
      final target = _pendingSeedFor(c);
      c.read(tasksProvider.notifier).acceptTask(
            taskId: target.id,
            hunterId: MockUsers.me.id,
          );
      final list = c.read(acceptedByMeProvider);
      expect(list.any((t) => t.id == target.id), true);
    });
  });
}
