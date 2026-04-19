import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_transactions.dart';
import '../models/transaction.dart';
import '../services/local_store.dart';
import 'auth_provider.dart';

class WalletNotifier extends Notifier<List<AppTransaction>> {
  @override
  List<AppTransaction> build() {
    final saved = LocalStore.readList(LocalStore.kTransactions);
    if (saved != null) {
      try {
        final list = saved.map(AppTransaction.fromJson).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      } catch (_) {
        // fall through to seed
      }
    }
    final list = List<AppTransaction>.from(MockTransactions.seed)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _persist(list);
    return list;
  }

  void _persist(List<AppTransaction> list) {
    LocalStore.writeList(
      LocalStore.kTransactions,
      list.map((t) => t.toJson()).toList(),
    );
  }

  void _prepend(AppTransaction tx) {
    state = [tx, ...state];
    _persist(state);
  }

  void escrowLock({
    required String taskId,
    required double amount,
    required String description,
    required String userId,
  }) {
    _prepend(AppTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      taskId: taskId,
      fromUserId: userId,
      amount: amount,
      type: TransactionType.escrowLock,
      description: description,
      createdAt: DateTime.now(),
    ));
  }

  void payout({
    required String taskId,
    required double amount,
    required String description,
    required String userId,
  }) {
    _prepend(AppTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      taskId: taskId,
      fromUserId: 'u_sys',
      toUserId: userId,
      amount: amount,
      type: TransactionType.payout,
      description: description,
      createdAt: DateTime.now(),
    ));
  }

  void refund({
    required String taskId,
    required double amount,
    required String description,
    required String userId,
  }) {
    _prepend(AppTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      taskId: taskId,
      fromUserId: 'u_sys',
      toUserId: userId,
      amount: amount,
      type: TransactionType.refund,
      description: description,
      createdAt: DateTime.now(),
    ));
  }

  void chargeFee({
    required String taskId,
    required double amount,
    required String userId,
    required String description,
  }) {
    _prepend(AppTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      taskId: taskId,
      fromUserId: userId,
      toUserId: 'u_sys',
      amount: amount,
      type: TransactionType.platformFee,
      description: description,
      createdAt: DateTime.now(),
    ));
  }

  void deposit({
    required double amount,
    required String method,
    required String userId,
  }) {
    _prepend(AppTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      fromUserId: 'u_sys',
      toUserId: userId,
      amount: amount,
      type: TransactionType.deposit,
      description: '入金 · $method',
      createdAt: DateTime.now(),
    ));
    ref.read(authProvider.notifier).adjustBalance(amount);
  }

  void requestWithdraw({
    required double amount,
    required String bank,
    required String account,
    required String userId,
    double fee = 0,
  }) {
    final masked = account.length > 4
        ? '****${account.substring(account.length - 4)}'
        : account;
    final suffix = fee > 0
        ? ' (手續費 ${fee.toStringAsFixed(0)} UC)'
        : '';
    _prepend(AppTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      fromUserId: userId,
      amount: amount,
      type: TransactionType.withdraw,
      description: '出金至 $bank $masked$suffix',
      createdAt: DateTime.now(),
    ));
    ref.read(authProvider.notifier).adjustBalance(-amount);
  }
}

final walletProvider =
    NotifierProvider<WalletNotifier, List<AppTransaction>>(WalletNotifier.new);
