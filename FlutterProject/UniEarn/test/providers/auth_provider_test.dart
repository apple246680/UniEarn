import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/data/mock/mock_users.dart';
import 'package:uniearn/models/user.dart';
import 'package:uniearn/providers/auth_provider.dart';

ProviderContainer _container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('AuthNotifier', () {
    test('seeds to MockUsers.me on first build', () {
      final c = _container();
      final user = c.read(authProvider);
      expect(user, isNotNull);
      expect(user!.id, MockUsers.me.id);
      expect(user.walletBalance, MockUsers.me.walletBalance);
    });

    test('logout clears state; login restores seed user', () {
      final c = _container();
      c.read(authProvider.notifier).logout();
      expect(c.read(authProvider), isNull);
      // currentUserProvider still returns a fallback for UI convenience.
      expect(c.read(currentUserProvider).id, MockUsers.me.id);

      c.read(authProvider.notifier).login();
      expect(c.read(authProvider)?.id, MockUsers.me.id);
    });

    test('adjustBalance applies delta (positive and negative)', () {
      final c = _container();
      final start = c.read(authProvider)!.walletBalance;
      c.read(authProvider.notifier).adjustBalance(100);
      expect(c.read(authProvider)!.walletBalance, start + 100);
      c.read(authProvider.notifier).adjustBalance(-250);
      expect(c.read(authProvider)!.walletBalance, start + 100 - 250);
    });

    test('adjustBalance is a no-op when logged out', () {
      final c = _container();
      c.read(authProvider.notifier).logout();
      c.read(authProvider.notifier).adjustBalance(500);
      expect(c.read(authProvider), isNull);
    });

    test('student ID lifecycle: submit → approve → reject → reset', () {
      final c = _container();
      final notifier = c.read(authProvider.notifier);

      notifier.submitStudentId();
      expect(c.read(authProvider)!.verificationStatus,
          VerificationStatus.pending);
      expect(c.read(authProvider)!.studentIdSubmittedAt, isNotNull);
      expect(c.read(authProvider)!.verificationNote, isNull);

      notifier.approveVerification();
      expect(c.read(authProvider)!.verificationStatus,
          VerificationStatus.approved);
      expect(c.read(authProvider)!.verificationNote, isNull);

      notifier.rejectVerification('照片模糊');
      expect(c.read(authProvider)!.verificationStatus,
          VerificationStatus.rejected);
      expect(c.read(authProvider)!.verificationNote, '照片模糊');

      notifier.resetVerification();
      expect(c.read(authProvider)!.verificationStatus,
          VerificationStatus.notSubmitted);
      expect(c.read(authProvider)!.verificationNote, isNull);
    });

    test('updateProfile replaces state when logged in', () {
      final c = _container();
      final before = c.read(authProvider)!;
      final updated = before.copyWith(displayName: '新名字', bio: 'hello');
      c.read(authProvider.notifier).updateProfile(updated);
      expect(c.read(authProvider)!.displayName, '新名字');
      expect(c.read(authProvider)!.bio, 'hello');
    });
  });
}
