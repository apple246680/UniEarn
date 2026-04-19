import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum TaskStatus { pending, inProgress, completed, cancelled }

extension TaskStatusLabel on TaskStatus {
  String get label => switch (this) {
    TaskStatus.pending => '等待接單',
    TaskStatus.inProgress => '進行中',
    TaskStatus.completed => '已完成',
    TaskStatus.cancelled => '已取消',
  };

  Color get background => switch (this) {
    TaskStatus.pending => AppColors.warning,
    TaskStatus.inProgress => AppColors.primary700,
    TaskStatus.completed => AppColors.success,
    TaskStatus.cancelled => AppColors.neutral400,
  };

  Color get foreground => switch (this) {
    TaskStatus.pending => AppColors.neutral900,
    TaskStatus.inProgress => AppColors.white,
    TaskStatus.completed => AppColors.white,
    TaskStatus.cancelled => AppColors.white,
  };
}

enum TaskCategory { errand, tutoring, lifehack, other }

extension TaskCategoryLabel on TaskCategory {
  String get label => switch (this) {
    TaskCategory.errand => '代買跑腿',
    TaskCategory.tutoring => '課業輔導',
    TaskCategory.lifehack => '生活互助',
    TaskCategory.other => '其他',
  };

  IconData get icon => switch (this) {
    TaskCategory.errand => Icons.local_cafe,
    TaskCategory.tutoring => Icons.menu_book,
    TaskCategory.lifehack => Icons.build,
    TaskCategory.other => Icons.more_horiz,
  };

  Color get background => switch (this) {
    TaskCategory.errand => AppColors.primary700,
    TaskCategory.tutoring => AppColors.info,
    TaskCategory.lifehack => AppColors.warning,
    TaskCategory.other => AppColors.neutral500,
  };

  Color get foreground => switch (this) {
    TaskCategory.errand => AppColors.white,
    TaskCategory.tutoring => AppColors.white,
    TaskCategory.lifehack => AppColors.neutral900,
    TaskCategory.other => AppColors.white,
  };
}

class Task {
  final String id;
  final String publisherId;
  final String? hunterId;
  final String title;
  final TaskCategory category;
  final String location;
  final DateTime? deadline;
  final String? description;
  final double reward;
  final TaskStatus status;
  final String verificationCode;
  final bool isUrgent;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.publisherId,
    required this.title,
    required this.category,
    required this.location,
    required this.reward,
    required this.status,
    required this.verificationCode,
    required this.createdAt,
    this.hunterId,
    this.deadline,
    this.description,
    this.isUrgent = false,
    this.acceptedAt,
    this.completedAt,
  });

  Task copyWith({
    String? hunterId,
    TaskStatus? status,
    DateTime? acceptedAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id,
      publisherId: publisherId,
      hunterId: hunterId ?? this.hunterId,
      title: title,
      category: category,
      location: location,
      deadline: deadline,
      description: description,
      reward: reward,
      status: status ?? this.status,
      verificationCode: verificationCode,
      isUrgent: isUrgent,
      createdAt: createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'publisherId': publisherId,
        'hunterId': hunterId,
        'title': title,
        'category': category.name,
        'location': location,
        'deadline': deadline?.toIso8601String(),
        'description': description,
        'reward': reward,
        'status': status.name,
        'verificationCode': verificationCode,
        'isUrgent': isUrgent,
        'createdAt': createdAt.toIso8601String(),
        'acceptedAt': acceptedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        publisherId: j['publisherId'] as String,
        hunterId: j['hunterId'] as String?,
        title: j['title'] as String,
        category: TaskCategory.values.byName(j['category'] as String),
        location: j['location'] as String,
        deadline: (j['deadline'] as String?) == null
            ? null
            : DateTime.parse(j['deadline'] as String),
        description: j['description'] as String?,
        reward: (j['reward'] as num).toDouble(),
        status: TaskStatus.values.byName(j['status'] as String),
        verificationCode: j['verificationCode'] as String,
        isUrgent: j['isUrgent'] as bool,
        createdAt: DateTime.parse(j['createdAt'] as String),
        acceptedAt: (j['acceptedAt'] as String?) == null
            ? null
            : DateTime.parse(j['acceptedAt'] as String),
        completedAt: (j['completedAt'] as String?) == null
            ? null
            : DateTime.parse(j['completedAt'] as String),
      );
}
