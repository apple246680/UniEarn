class Rating {
  final String id;
  final String taskId;
  final String fromUserId;
  final String toUserId;
  final int score; // 1-5
  final String? comment;
  final List<String> tags;
  final DateTime createdAt;

  const Rating({
    required this.id,
    required this.taskId,
    required this.fromUserId,
    required this.toUserId,
    required this.score,
    required this.createdAt,
    this.comment,
    this.tags = const [],
  });
}

class RatingPresets {
  RatingPresets._();

  static const List<String> tags = [
    '準時完成',
    '態度友善',
    '溝通順暢',
    '任務描述清楚',
    '下次還合作',
  ];
}
