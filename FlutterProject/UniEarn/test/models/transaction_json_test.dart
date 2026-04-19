import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/models/transaction.dart';

void main() {
  test('AppTransaction.fromJson(toJson) round-trips', () {
    final original = AppTransaction(
      id: 'tx_1',
      taskId: 't1',
      fromUserId: 'u_me',
      toUserId: 'u_1',
      amount: 150.0,
      type: TransactionType.withdraw,
      description: '出金至 國泰世華 ****5678',
      createdAt: DateTime.parse('2026-04-17T14:32:05.000Z'),
    );
    final roundTripped = AppTransaction.fromJson(original.toJson());
    expect(roundTripped.id, original.id);
    expect(roundTripped.taskId, original.taskId);
    expect(roundTripped.fromUserId, original.fromUserId);
    expect(roundTripped.toUserId, original.toUserId);
    expect(roundTripped.amount, original.amount);
    expect(roundTripped.type, original.type);
    expect(roundTripped.description, original.description);
    expect(roundTripped.createdAt.isAtSameMomentAs(original.createdAt), true);
  });
}
