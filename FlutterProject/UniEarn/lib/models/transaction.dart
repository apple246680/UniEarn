import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum TransactionType {
  welcomeBonus,
  escrowLock,
  payout,
  refund,
  deposit,
  withdraw,
  platformFee,
}

extension TransactionTypeLabel on TransactionType {
  String get label => switch (this) {
    TransactionType.welcomeBonus => '註冊體驗金',
    TransactionType.escrowLock => '託管扣款',
    TransactionType.payout => '接單收入',
    TransactionType.refund => '任務退款',
    TransactionType.deposit => '入金',
    TransactionType.withdraw => '出金申請',
    TransactionType.platformFee => '平台手續費',
  };

  IconData get icon => switch (this) {
    TransactionType.welcomeBonus => Icons.card_giftcard,
    TransactionType.escrowLock => Icons.lock_outline,
    TransactionType.payout => Icons.payments_outlined,
    TransactionType.refund => Icons.undo,
    TransactionType.deposit => Icons.arrow_downward,
    TransactionType.withdraw => Icons.arrow_upward,
    TransactionType.platformFee => Icons.percent,
  };

  bool get isInflow => switch (this) {
    TransactionType.welcomeBonus => true,
    TransactionType.escrowLock => false,
    TransactionType.payout => true,
    TransactionType.refund => true,
    TransactionType.deposit => true,
    TransactionType.withdraw => false,
    TransactionType.platformFee => false,
  };

  Color get color =>
      isInflow ? AppColors.success : AppColors.error;
}

class AppTransaction {
  final String id;
  final String? taskId;
  final String fromUserId;
  final String? toUserId;
  final double amount;
  final TransactionType type;
  final String description;
  final DateTime createdAt;

  const AppTransaction({
    required this.id,
    required this.fromUserId,
    required this.amount,
    required this.type,
    required this.description,
    required this.createdAt,
    this.taskId,
    this.toUserId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'fromUserId': fromUserId,
        'toUserId': toUserId,
        'amount': amount,
        'type': type.name,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppTransaction.fromJson(Map<String, dynamic> j) => AppTransaction(
        id: j['id'] as String,
        taskId: j['taskId'] as String?,
        fromUserId: j['fromUserId'] as String,
        toUserId: j['toUserId'] as String?,
        amount: (j['amount'] as num).toDouble(),
        type: TransactionType.values.byName(j['type'] as String),
        description: j['description'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
