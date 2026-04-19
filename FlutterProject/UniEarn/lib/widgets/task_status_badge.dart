import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class TaskStatusBadge extends StatelessWidget {
  final TaskStatus status;

  const TaskStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sp.s2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: Rad.brPill,
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: status.foreground,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
