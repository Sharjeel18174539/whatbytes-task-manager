import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task.dart';

Color priorityColor(TaskPriority p) => switch (p) {
  TaskPriority.high => AppColors.high,
  TaskPriority.medium => AppColors.medium,
  TaskPriority.low => AppColors.low,
};

class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: priorityColor(priority),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        priority.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
