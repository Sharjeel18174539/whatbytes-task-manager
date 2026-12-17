import 'package:dartz/dartz.dart' hide Task;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/usecases/task_usecases.dart';

part 'tasks_event.dart';
part 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  TasksBloc({
    required this.userId,
    required this._watchTasks,
    required this._addTask,
    required this._updateTask,
    required this._deleteTask,
    required ToggleTaskCompletion toggleTaskCompletion,
  }) : _toggle = toggleTaskCompletion,
       super(const TasksState()) {
    on<TasksSubscriptionRequested>(_onSubscriptionRequested);
    on<TaskAdded>(
      (e, emit) => _handle(emit, _addTask(TaskParams(userId, e.task))),
    );
    on<TaskUpdated>(
      (e, emit) => _handle(emit, _updateTask(TaskParams(userId, e.task))),
    );
    on<TaskCompletionToggled>(
      (e, emit) => _handle(emit, _toggle(TaskParams(userId, e.task))),
    );
    on<TaskDeleted>(_onDeleted);
    on<TaskDeletionUndone>(_onDeletionUndone);
    on<TasksFilterChanged>((e, emit) => emit(state.copyWith(filter: e.filter)));
  }

  final String userId;
  final WatchTasks _watchTasks;
  final AddTask _addTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final ToggleTaskCompletion _toggle;

  Future<void> _onSubscriptionRequested(
    TasksSubscriptionRequested event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(status: TasksStatus.loading, clearError: true));
    await emit.forEach<Either<Failure, List<Task>>>(
      _watchTasks(userId),
      onData: (result) => result.fold(
        (f) => state.copyWith(
          status: TasksStatus.failure,
          errorMessage: f.message,
        ),
        (tasks) => state.copyWith(
          status: TasksStatus.success,
          tasks: tasks,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onDeleted(TaskDeleted event, Emitter<TasksState> emit) async {
    // Hide it straight away so a swiped-away tile does not come back.
    emit(
      state.copyWith(
        tasks: state.tasks.where((t) => t.id != event.task.id).toList(),
        lastDeleted: event.task,
        clearError: true,
      ),
    );
    final result = await _deleteTask(TaskParams(userId, event.task));
    result.fold((f) => emit(state.copyWith(errorMessage: f.message)), (_) {});
  }

  Future<void> _onDeletionUndone(
    TaskDeletionUndone event,
    Emitter<TasksState> emit,
  ) async {
    final task = state.lastDeleted;
    if (task == null) return;
    emit(state.copyWith(clearLastDeleted: true));
    await _handle(emit, _updateTask(TaskParams(userId, task)));
  }

  Future<void> _handle<T>(
    Emitter<TasksState> emit,
    Future<Either<Failure, T>> action,
  ) async {
    emit(state.copyWith(clearError: true));
    final result = await action;
    result.fold((f) => emit(state.copyWith(errorMessage: f.message)), (_) {});
  }
}
