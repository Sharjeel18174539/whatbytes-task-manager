import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Stream<List<TaskModel>> watchTasks(String userId);
  Future<TaskModel> addTask(String userId, TaskModel task);
  Future<void> setTask(String userId, TaskModel task);
  Future<void> deleteTask(String userId, String taskId);
  Future<void> setCompleted(String userId, String taskId, bool completed);
}

/// Tasks live at `users/{uid}/tasks/{taskId}`.
class FirestoreTaskDataSource implements TaskRemoteDataSource {
  FirestoreTaskDataSource(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _tasks(String userId) =>
      _db.collection('users').doc(userId).collection('tasks');

  @override
  Stream<List<TaskModel>> watchTasks(String userId) => _tasks(userId)
      .orderBy('dueDate')
      .snapshots()
      .map((s) => s.docs.map(TaskModel.fromDoc).toList())
      .handleError((Object e) => throw ServerException(_message(e)));

  @override
  Future<TaskModel> addTask(String userId, TaskModel task) => _guard(() async {
    final ref = _tasks(userId).doc();
    final created = TaskModel.fromEntity(
      task.copyWith(id: ref.id, createdAt: DateTime.now()),
    );
    // Not awaited on purpose: with offline persistence the write is
    // applied locally at once and synced when the network is back.
    _send(ref.set(created.toMap()));
    return created;
  });

  @override
  Future<void> setTask(String userId, TaskModel task) => _guard(() async {
    _send(_tasks(userId).doc(task.id).set(task.toMap()));
  });

  @override
  Future<void> deleteTask(String userId, String taskId) => _guard(() async {
    _send(_tasks(userId).doc(taskId).delete());
  });

  @override
  Future<void> setCompleted(String userId, String taskId, bool completed) =>
      _guard(() async {
        _send(
          _tasks(userId).doc(taskId).update({
            'isCompleted': completed,
            'updatedAt': FieldValue.serverTimestamp(),
          }),
        );
      });

  /// Firestore applies writes to the local cache at once; the returned
  /// future only completes when the server confirms. A rejected write is
  /// rolled back locally and the live stream shows the real state.
  static void _send(Future<void> write) {
    write.catchError((Object e) {
      debugPrint('Firestore write failed: ${_message(e)}');
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw ServerException(_message(e));
    }
  }

  static String _message(Object e) {
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'You do not have permission to access these tasks.';
      }
      if (e.code == 'unavailable') {
        return 'Could not reach the server. Changes will sync when online.';
      }
      return e.message ?? 'Something went wrong with the server.';
    }
    return 'Something went wrong. Please try again.';
  }
}
