import '../../models/transaction.dart';

class MockTransactions {
  MockTransactions._();

  static final DateTime _now = DateTime.now();
  static DateTime _minAgo(int m) => _now.subtract(Duration(minutes: m));
  static DateTime _daysAgo(int d) => _now.subtract(Duration(days: d));

  /// Transactions where u_me participated, newest first.
  static final List<AppTransaction> seed = [
    AppTransaction(
      id: 'tx_1',
      taskId: 't7',
      fromUserId: 'u_me',
      amount: 150,
      type: TransactionType.escrowLock,
      description: '幫忙買大門口的滷味 — 託管扣款',
      createdAt: _minAgo(45),
    ),
    AppTransaction(
      id: 'tx_2',
      taskId: 't1',
      fromUserId: 'u_me',
      amount: 80,
      type: TransactionType.escrowLock,
      description: '幫忙代買學餐炸雞套餐 — 託管扣款',
      createdAt: _minAgo(4),
    ),
    AppTransaction(
      id: 'tx_3',
      taskId: 't9',
      fromUserId: 'u_7',
      toUserId: 'u_me',
      amount: 50,
      type: TransactionType.payout,
      description: '晚餐時間幫買手搖飲 — 接單收入',
      createdAt: _daysAgo(2).add(const Duration(hours: 1)),
    ),
    AppTransaction(
      id: 'tx_3b',
      taskId: 't9',
      fromUserId: 'u_me',
      toUserId: 'u_sys',
      amount: 5,
      type: TransactionType.platformFee,
      description: '晚餐時間幫買手搖飲 — 平台手續費 (接單)',
      createdAt: _daysAgo(2).add(const Duration(hours: 1, seconds: 1)),
    ),
    AppTransaction(
      id: 'tx_4',
      taskId: 't10',
      fromUserId: 'u_me',
      amount: 25,
      type: TransactionType.escrowLock,
      description: '幫忙借印表機列印履歷 — 託管扣款',
      createdAt: _daysAgo(5),
    ),
    AppTransaction(
      id: 'tx_5',
      fromUserId: 'u_sys',
      toUserId: 'u_me',
      amount: 170,
      type: TransactionType.payout,
      description: '校園路線代跑 — 接單收入',
      createdAt: _daysAgo(7),
    ),
    AppTransaction(
      id: 'tx_6',
      fromUserId: 'u_me',
      toUserId: 'u_sys',
      amount: 60,
      type: TransactionType.escrowLock,
      description: '過期任務 — 託管扣款',
      createdAt: _daysAgo(9),
    ),
    AppTransaction(
      id: 'tx_7',
      fromUserId: 'u_sys',
      toUserId: 'u_me',
      amount: 60,
      type: TransactionType.refund,
      description: '過期任務 — 任務退款',
      createdAt: _daysAgo(9).add(const Duration(hours: 1)),
    ),
    AppTransaction(
      id: 'tx_8',
      fromUserId: 'u_sys',
      toUserId: 'u_me',
      amount: 120,
      type: TransactionType.payout,
      description: '課堂筆記整理 — 接單收入',
      createdAt: _daysAgo(14),
    ),
    AppTransaction(
      id: 'tx_9',
      fromUserId: 'u_sys',
      toUserId: 'u_me',
      amount: 50,
      type: TransactionType.welcomeBonus,
      description: '註冊體驗金 — 歡迎加入 UniEarn',
      createdAt: _daysAgo(21),
    ),
    AppTransaction(
      id: 'tx_10',
      fromUserId: 'u_sys',
      toUserId: 'u_me',
      amount: 500,
      type: TransactionType.deposit,
      description: '入金 · 虛擬帳號',
      createdAt: _daysAgo(3),
    ),
    AppTransaction(
      id: 'tx_11',
      fromUserId: 'u_me',
      amount: 2000,
      type: TransactionType.withdraw,
      description: '出金至 國泰世華 ****5678',
      createdAt: _daysAgo(11),
    ),
  ];
}
