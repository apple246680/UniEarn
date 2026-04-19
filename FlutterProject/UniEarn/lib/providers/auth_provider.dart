import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_users.dart';
import '../models/user.dart';
import '../services/local_store.dart';

class AuthNotifier extends Notifier<User?> {
  @override
  User? build() {
    final saved = LocalStore.readObject(LocalStore.kAuthUser);
    if (saved != null) {
      try {
        return User.fromJson(saved);
      } catch (_) {
        // corrupt payload — fall through to demo seed
      }
    }
    final u = MockUsers.me;
    _persist(u);
    return u;
  }

  void _persist(User? u) {
    LocalStore.writeObject(LocalStore.kAuthUser, u?.toJson());
  }

  void login() {
    final u = MockUsers.me;
    state = u;
    _persist(u);
  }

  void logout() {
    state = null;
    _persist(null);
  }

  void updateProfile(User updated) {
    if (state == null) return;
    state = updated;
    _persist(updated);
  }

  void adjustBalance(double delta) {
    final u = state;
    if (u == null) return;
    final next = u.copyWith(walletBalance: u.walletBalance + delta);
    state = next;
    _persist(next);
  }

  void submitStudentId({String? url}) {
    final u = state;
    if (u == null) return;
    final next = u.copyWith(
      verificationStatus: VerificationStatus.pending,
      studentIdUrl: url ?? 'mock://student_id/${u.id}.jpg',
      studentIdSubmittedAt: DateTime.now(),
      clearVerificationNote: true,
    );
    state = next;
    _persist(next);
  }

  void approveVerification() {
    final u = state;
    if (u == null) return;
    final next = u.copyWith(
      verificationStatus: VerificationStatus.approved,
      clearVerificationNote: true,
    );
    state = next;
    _persist(next);
  }

  void rejectVerification(String reason) {
    final u = state;
    if (u == null) return;
    final next = u.copyWith(
      verificationStatus: VerificationStatus.rejected,
      verificationNote: reason,
    );
    state = next;
    _persist(next);
  }

  void resetVerification() {
    final u = state;
    if (u == null) return;
    final next = u.copyWith(
      verificationStatus: VerificationStatus.notSubmitted,
      clearVerificationNote: true,
    );
    state = next;
    _persist(next);
  }
}

final authProvider = NotifierProvider<AuthNotifier, User?>(AuthNotifier.new);

/// Current user or a fallback (demo convenience to avoid null checks in UI).
final currentUserProvider = Provider<User>((ref) {
  return ref.watch(authProvider) ?? MockUsers.me;
});
