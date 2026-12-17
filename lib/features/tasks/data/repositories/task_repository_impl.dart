import 'package:dartz/dartz.dart' hide Task;

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._remote);
  final TaskRemoteDataSource _remote;

  @override
  Stream<Either<Failure, List<Task>>> watchTasks(String userId) async* {
    try {
      await for (final tasks in _remote.watchTasks(userId)) {
        yield Right(tasks);
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Task>> addTask(String userId, Task task) =>
      _run(() => _remote.addTask(userId, TaskModel.fromEntity(task)));

  @override
  Future<Either<Failure, Unit>> updateTask(String userId, Task task) =>
      _run(() async {
        await _remote.setTask(userId, TaskModel.fromEntity(task));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteTask(String userId, String taskId) =>
      _run(() async {
        await _remote.deleteTask(userId, taskId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setCompleted(
    String userId,
    String taskId,
    bool completed,
  ) => _run(() async {
    await _remote.setCompleted(userId, taskId, completed);
    return unit;
  });

  Future<Either<Failure, T>> _run<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
