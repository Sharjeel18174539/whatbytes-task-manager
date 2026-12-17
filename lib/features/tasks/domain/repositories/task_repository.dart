import 'package:dartz/dartz.dart' hide Task;

import '../../../../core/error/failures.dart';
import '../entities/task.dart';

abstract class TaskRepository {
  /// Live list of the user's tasks, sorted by due date.
  Stream<Either<Failure, List<Task>>> watchTasks(String userId);

  /// Creates a task and returns it with its new id.
  Future<Either<Failure, Task>> addTask(String userId, Task task);

  /// Writes the whole task. Also recreates a deleted task (undo).
  Future<Either<Failure, Unit>> updateTask(String userId, Task task);

  Future<Either<Failure, Unit>> deleteTask(String userId, String taskId);

  Future<Either<Failure, Unit>> setCompleted(
    String userId,
    String taskId,
    bool completed,
  );
}
