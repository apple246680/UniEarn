import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_ratings.dart';
import '../models/rating.dart';

class RatingsNotifier extends Notifier<List<Rating>> {
  @override
  List<Rating> build() {
    return List<Rating>.from(MockRatings.seed);
  }

  void submit({
    required String taskId,
    required String fromUserId,
    required String toUserId,
    required int score,
    String? comment,
    List<String> tags = const [],
  }) {
    final r = Rating(
      id: 'r_${DateTime.now().millisecondsSinceEpoch}',
      taskId: taskId,
      fromUserId: fromUserId,
      toUserId: toUserId,
      score: score,
      comment: comment,
      tags: tags,
      createdAt: DateTime.now(),
    );
    state = [...state, r];
  }

  List<Rating> forTask(String taskId) {
    return state.where((r) => r.taskId == taskId).toList();
  }

  Rating? from({required String taskId, required String fromUserId}) {
    try {
      return state.firstWhere(
        (r) => r.taskId == taskId && r.fromUserId == fromUserId,
      );
    } catch (_) {
      return null;
    }
  }

  bool bothPartiesRated({
    required String taskId,
    required String publisherId,
    required String hunterId,
  }) {
    final pub = from(taskId: taskId, fromUserId: publisherId);
    final hun = from(taskId: taskId, fromUserId: hunterId);
    return pub != null && hun != null;
  }
}

final ratingsProvider =
    NotifierProvider<RatingsNotifier, List<Rating>>(RatingsNotifier.new);

final ratingsForTaskProvider =
    Provider.family<List<Rating>, String>((ref, taskId) {
  return ref.watch(ratingsProvider).where((r) => r.taskId == taskId).toList();
});
