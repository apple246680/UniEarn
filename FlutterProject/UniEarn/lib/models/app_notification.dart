import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum NotificationType {
  taskAccepted,
  taskCompleted,
  rating,
  chat,
  cancelled,
  system,
}

extension NotificationTypeLabel on NotificationType {
  IconData get icon => switch (this) {
    NotificationType.taskAccepted => Icons.bolt,
    NotificationType.taskCompleted => Icons.check_circle_outline,
    NotificationType.rating => Icons.star_outline,
    NotificationType.chat => Icons.chat_bubble_outline,
    NotificationType.cancelled => Icons.cancel_outlined,
    NotificationType.system => Icons.notifications_none,
  };

  Color get color => switch (this) {
    NotificationType.taskAccepted => AppColors.accent600,
    NotificationType.taskCompleted => AppColors.success,
    NotificationType.rating => AppColors.warning,
    NotificationType.chat => AppColors.info,
    NotificationType.cancelled => AppColors.error,
    NotificationType.system => AppColors.primary700,
  };
}

class AppNotification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final String? taskId;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.taskId,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      userId: userId,
      type: type,
      title: title,
      body: body,
      taskId: taskId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'type': type.name,
        'title': title,
        'body': body,
        'taskId': taskId,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) =>
      AppNotification(
        id: j['id'] as String,
        userId: j['userId'] as String,
        type: NotificationType.values.byName(j['type'] as String),
        title: j['title'] as String,
        body: j['body'] as String,
        taskId: j['taskId'] as String?,
        isRead: j['isRead'] as bool,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
