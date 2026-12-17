import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide Task;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/core/error/failures.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/domain/usecases/task_usecases.dart';
import 'package:task_manager/features/tasks/presentation/bloc/tasks_bloc.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository repo;
  final task = Task(
    id: '1',
    title: 'Call Charlotte',
    description: '',
    dueDate: DateTime(2026, 5, 2),
    priority: TaskPriority.high,
  );

  setUpAll(() => registerFallbackValue(task));
  setUp(() => repo = MockTaskRepository());

  TasksBloc build() => TasksBloc(
    userId: 'u1',
    watchTasks: WatchTasks(repo),
    addTask: AddTask(repo),
    updateTask: UpdateTask(repo),
    deleteTask: DeleteTask(repo),
    toggleTaskCompletion: ToggleTaskCompletion(repo),
  );

  blocTest<TasksBloc, TasksState>(
    'loads tasks from the stream',
    setUp: () => when(
      () => repo.watchTasks('u1'),
    ).thenAnswer((_) => Stream.value(Right([task]))),
    build: build,
    act: (b) => b.add(const TasksSubscriptionRequested()),
    expect: () => [
      const TasksState(),
      TasksState(status: TasksStatus.success, tasks: [task]),
    ],
  );

  blocTest<TasksBloc, TasksState>(
    'shows an error when the stream fails',
    setUp: () => when(
      () => repo.watchTasks('u1'),
    ).thenAnswer((_) => Stream.value(const Left(ServerFailure('offline')))),
    build: build,
    act: (b) => b.add(const TasksSubscriptionRequested()),
    expect: () => [
      const TasksState(),
      const TasksState(status: TasksStatus.failure, errorMessage: 'offline'),
    ],
  );

  blocTest<TasksBloc, TasksState>(
    'toggle flips completion through the repository',
    setUp: () => when(
      () => repo.setCompleted('u1', '1', true),
    ).thenAnswer((_) async => const Right(unit)),
    build: build,
    act: (b) => b.add(TaskCompletionToggled(task)),
    verify: (_) => verify(() => repo.setCompleted('u1', '1', true)).called(1),
  );

  blocTest<TasksBloc, TasksState>(
    'delete removes the task at once and keeps it for undo',
    setUp: () => when(
      () => repo.deleteTask('u1', '1'),
    ).thenAnswer((_) async => const Right(unit)),
    build: build,
    seed: () => TasksState(status: TasksStatus.success, tasks: [task]),
    act: (b) => b.add(TaskDeleted(task)),
    expect: () => [
      TasksState(
        status: TasksStatus.success,
        tasks: const [],
        lastDeleted: task,
      ),
    ],
  );

  blocTest<TasksBloc, TasksState>(
    'adding a task with an empty title fails without calling the backend',
    build: build,
    act: (b) => b.add(TaskAdded(task.copyWith(title: '  '))),
    expect: () => [
      const TasksState(),
      const TasksState(errorMessage: 'Task title cannot be empty.'),
    ],
    verify: (_) => verifyNever(() => repo.addTask(any(), any())),
  );

  blocTest<TasksBloc, TasksState>(
    'filter change updates visible tasks',
    build: build,
    seed: () => TasksState(status: TasksStatus.success, tasks: [task]),
    act: (b) => b.add(
      const TasksFilterChanged(TaskFilter(status: TaskStatusFilter.completed)),
    ),
    verify: (b) => expect(b.state.visibleTasks, isEmpty),
  );
}
