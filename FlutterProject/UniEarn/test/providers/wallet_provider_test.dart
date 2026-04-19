import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/models/transaction.dart';
import 'package:uniearn/providers/auth_provider.dart';
import 'package:uniearn/providers/wallet_provider.dart';

ProviderContainer _container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('WalletNotifier', () {
    test('escrowLock prepends a new tx without touching balance directly', () {
      final c = _container();
      final startBalance = c.read(authProvider)!.walletBalance;
      final startCount = c.read(walletProvider).length;

      c.read(walletProvider.notifier).escrowLock(
            taskId: 't_test',
            amount: 60,
            description: 'X — 託管扣款',
            userId: 'u_me',
          );

      final txs = c.read(walletProvider);
      expect(txs.length, startCount + 1);
      expect(txs.first.type, TransactionType.escrowLock);
      expect(txs.first.amount, 60);
      expect(txs.first.taskId, 't_test');
      // escrowLock does NOT adjust balance; caller (TasksNotifier) does.
      expect(c.read(authProvider)!.walletBalance, startBalance);
    });

    test('payout prepends a tx flagged as inflow', () {
      final c = _container();
      c.read(walletProvider.notifier).payout(
            taskId: 't_test',
            amount: 120,
            description: 'X — 接單收入',
            userId: 'u_me',
          );
      final tx = c.read(walletProvider).first;
      expect(tx.type, TransactionType.payout);
      expect(tx.type.isInflow, true);
      expect(tx.toUserId, 'u_me');
    });

    test('refund prepends a refund tx to current user', () {
      final c = _container();
      c.read(walletProvider.notifier).refund(
            taskId: 't_test',
            amount: 80,
            description: 'X — 任務退款',
            userId: 'u_me',
          );
      final tx = c.read(walletProvider).first;
      expect(tx.type, TransactionType.refund);
      expect(tx.toUserId, 'u_me');
    });

    test('deposit increases balance and prepends deposit tx', () {
      final c = _container();
      final startBalance = c.read(authProvider)!.walletBalance;

      c.read(walletProvider.notifier).deposit(
            amount: 500,
            method: '虛擬帳號',
            userId: 'u_me',
          );

      expect(c.read(authProvider)!.walletBalance, startBalance + 500);
      final tx = c.read(walletProvider).first;
      expect(tx.type, TransactionType.deposit);
      expect(tx.amount, 500);
      expect(tx.description, contains('虛擬帳號'));
    });

    test('requestWithdraw deducts balance, masks account, appends fee note',
        () {
      final c = _container();
      final startBalance = c.read(authProvider)!.walletBalance;

      c.read(walletProvider.notifier).requestWithdraw(
            amount: 1000,
            bank: '國泰世華',
            account: '1234567890',
            userId: 'u_me',
            fee: 30,
          );

      expect(c.read(authProvider)!.walletBalance, startBalance - 1000);
      final tx = c.read(walletProvider).first;
      expect(tx.type, TransactionType.withdraw);
      expect(tx.amount, 1000);
      // last 4 digits masked
      expect(tx.description, contains('****7890'));
      expect(tx.description, contains('手續費'));
    });

    test('requestWithdraw without fee does not append fee note', () {
      final c = _container();
      c.read(walletProvider.notifier).requestWithdraw(
            amount: 200,
            bank: '台新',
            account: '9999',
            userId: 'u_me',
          );
      final tx = c.read(walletProvider).first;
      expect(tx.description, isNot(contains('手續費')));
    });

    test('chargeFee prepends a platformFee tx flagged as outflow', () {
      final c = _container();
      c.read(walletProvider.notifier).chargeFee(
            taskId: 't_test',
            amount: 5,
            userId: 'u_me',
            description: 'X — 平台手續費 (發單)',
          );
      final tx = c.read(walletProvider).first;
      expect(tx.type, TransactionType.platformFee);
      expect(tx.type.isInflow, false);
      expect(tx.amount, 5);
      expect(tx.fromUserId, 'u_me');
      expect(tx.toUserId, 'u_sys');
    });
  });
}
