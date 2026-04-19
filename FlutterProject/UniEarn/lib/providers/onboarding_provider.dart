import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_store.dart';

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() => LocalStore.readBool(LocalStore.kOnboarding);

  void complete() {
    state = true;
    LocalStore.writeBool(LocalStore.kOnboarding, true);
  }

  void reset() {
    state = false;
    LocalStore.writeBool(LocalStore.kOnboarding, false);
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);
