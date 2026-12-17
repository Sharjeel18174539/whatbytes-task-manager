import 'package:equatable/equatable.dart';

import 'task.dart';

enum TaskStatusFilter {
  all,
  incomplete,
  completed;

  String get label => switch (this) {
    TaskStatusFilter.all => 'All',
    TaskStatusFilter.incomplete => 'Incomplete',
    TaskStatusFilter.completed => 'Completed',
  };
}

class TaskFilter extends Equatable {
  const TaskFilter({
    this.status = TaskStatusFilter.all,
    this.priority,
    this.query = '',
  });

  final TaskStatusFilter status;

  /// Null means every priority.
  final TaskPriority? priority;
  final String query;

  bool get isActive => status != TaskStatusFilter.all || priority != null;

  /// Filters by status, priority and search text, then sorts by due date
  /// (earliest first). Tasks due the same day are ordered by priority.
  List<Task> apply(List<Task> tasks) {
    final q = query.trim().toLowerCase();
    final result =
        tasks.where((t) {
          if (status == TaskStatusFilter.completed && !t.isCompleted) {
            return false;
          }
          if (status == TaskStatusFilter.incomplete && t.isCompleted) {
            return false;
          }
          if (priority != null && t.priority != priority) return false;
          if (q.isNotEmpty &&
              !t.title.toLowerCase().contains(q) &&
              !t.description.toLowerCase().contains(q)) {
            return false;
          }
          return true;
        }).toList()..sort((a, b) {
          final byDate = a.dueDate.compareTo(b.dueDate);
          if (byDate != 0) return byDate;
          return b.priority.weight.compareTo(a.priority.weight);
        });
    return result;
  }

  TaskFilter copyWith({
    TaskStatusFilter? status,
    TaskPriority? priority,
    bool clearPriority = false,
    String? query,
  }) {
    return TaskFilter(
      status: status ?? this.status,
      priority: clearPriority ? null : (priority ?? this.priority),
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [status, priority, query];
}
