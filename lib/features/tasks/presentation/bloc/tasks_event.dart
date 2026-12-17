part of 'tasks_bloc.dart';

sealed class TasksEvent extends Equatable {
  const TasksEvent();

  @override
  List<Object?> get props => [];
}

class TasksSubscriptionRequested extends TasksEvent {
  const TasksSubscriptionRequested();
}

class TaskAdded extends TasksEvent {
  const TaskAdded(this.task);
  final Task task;

  @override
  List<Object?> get props => [task];
}

class TaskUpdated extends TasksEvent {
  const TaskUpdated(this.task);
  final Task task;

  @override
  List<Object?> get props => [task];
}

class TaskDeleted extends TasksEvent {
  const TaskDeleted(this.task);
  final Task task;

  @override
  List<Object?> get props => [task];
}

class TaskDeletionUndone extends TasksEvent {
  const TaskDeletionUndone();
}

class TaskCompletionToggled extends TasksEvent {
  const TaskCompletionToggled(this.task);
  final Task task;

  @override
  List<Object?> get props => [task];
}

class TasksFilterChanged extends TasksEvent {
  const TasksFilterChanged(this.filter);
  final TaskFilter filter;

  @override
  List<Object?> get props => [filter];
}
