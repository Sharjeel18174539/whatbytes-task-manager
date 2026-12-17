import 'package:dartz/dartz.dart' hide Task;
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class TaskParams extends Equatable {
  const TaskParams(this.userId, this.task);
  final String userId;
  final Task task;

  @override
  List<Object?> get props => [userId, task];
}

class WatchTasks implements StreamUseCase<List<Task>, String> {
  const WatchTasks(this._repository);
  final TaskRepository _repository;

  @override
  Stream<Either<Failure, List<Task>>> call(String userId) =>
      _repository.watchTasks(userId);
}

class AddTask implements UseCase<Task, TaskParams> {
  const AddTask(this._repository);
  final TaskRepository _repository;

  @override
  Future<Either<Failure, Task>> call(TaskParams params) async {
    final invalid = _validate(params.task);
    if (invalid != null) return Left(invalid);
    return _repository.addTask(params.userId, params.task);
  }
}

class UpdateTask implements UseCase<Unit, TaskParams> {
  const UpdateTask(this._repository);
  final TaskRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(TaskParams params) async {
    final invalid = _validate(params.task);
    if (invalid != null) return Left(invalid);
    return _repository.updateTask(params.userId, params.task);
  }
}

class DeleteTask implements UseCase<Unit, TaskParams> {
  const DeleteTask(this._repository);
  final TaskRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(TaskParams params) =>
      _repository.deleteTask(params.userId, params.task.id);
}

class ToggleTaskCompletion implements UseCase<Unit, TaskParams> {
  const ToggleTaskCompletion(this._repository);
  final TaskRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(TaskParams params) => _repository
      .setCompleted(params.userId, params.task.id, !params.task.isCompleted);
}

Failure? _validate(Task task) {
  if (task.title.trim().isEmpty) {
    return const ServerFailure('Task title cannot be empty.');
  }
  return null;
}
