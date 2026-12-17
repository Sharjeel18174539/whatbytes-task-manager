import 'package:equatable/equatable.dart';

enum TaskPriority {
  low,
  medium,
  high;

  String get label => switch (this) {
    TaskPriority.low => 'Low',
    TaskPriority.medium => 'Medium',
    TaskPriority.high => 'High',
  };

  /// Higher number means more urgent.
  int get weight => index;

  static TaskPriority fromName(String? name) => TaskPriority.values.firstWhere(
    (p) => p.name == name,
    orElse: () => TaskPriority.medium,
  );
}

class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
    this.createdAt,
  });

  /// Empty for a task that has not been saved yet.
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime? createdAt;

  bool isOverdue(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return !isCompleted && dueDate.isBefore(today);
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    dueDate,
    priority,
    isCompleted,
    createdAt,
  ];
}
