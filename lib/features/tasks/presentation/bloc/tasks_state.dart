part of 'tasks_bloc.dart';

enum TasksStatus { loading, success, failure }

class TasksState extends Equatable {
  const TasksState({
    this.status = TasksStatus.loading,
    this.tasks = const [],
    this.filter = const TaskFilter(),
    this.lastDeleted,
    this.errorMessage,
  });

  final TasksStatus status;

  /// Every task of the user, unfiltered.
  final List<Task> tasks;
  final TaskFilter filter;
  final Task? lastDeleted;
  final String? errorMessage;

  /// Tasks after filters and search, sorted by due date.
  List<Task> get visibleTasks => filter.apply(tasks);

  TasksState copyWith({
    TasksStatus? status,
    List<Task>? tasks,
    TaskFilter? filter,
    Task? lastDeleted,
    bool clearLastDeleted = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      lastDeleted: clearLastDeleted ? null : (lastDeleted ?? this.lastDeleted),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, tasks, filter, lastDeleted, errorMessage];
}
