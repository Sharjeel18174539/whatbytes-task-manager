import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:task_manager/features/tasks/domain/entities/task_section.dart';

Task t(
  String id,
  DateTime due, {
  TaskPriority p = TaskPriority.medium,
  bool done = false,
}) => Task(
  id: id,
  title: 'Task $id',
  description: id == 'b' ? 'dentist' : '',
  dueDate: due,
  priority: p,
  isCompleted: done,
);

void main() {
  final may1 = DateTime(2026, 5, 1);
  final tasks = [
    t('c', DateTime(2026, 5, 9), p: TaskPriority.low),
    t('a', may1, p: TaskPriority.low, done: true),
    t('b', may1, p: TaskPriority.high),
    t('d', DateTime(2026, 5, 2)),
  ];

  test('sorts by due date, then by priority', () {
    final ids = const TaskFilter().apply(tasks).map((e) => e.id).toList();
    expect(ids, ['b', 'a', 'd', 'c']);
  });

  test('filters by status', () {
    expect(
      const TaskFilter(
        status: TaskStatusFilter.completed,
      ).apply(tasks).map((e) => e.id),
      ['a'],
    );
    expect(
      const TaskFilter(
        status: TaskStatusFilter.incomplete,
      ).apply(tasks).map((e) => e.id),
      ['b', 'd', 'c'],
    );
  });

  test('filters by priority and status together', () {
    final r = const TaskFilter(
      status: TaskStatusFilter.incomplete,
      priority: TaskPriority.low,
    ).apply(tasks);
    expect(r.map((e) => e.id), ['c']);
  });

  test('search matches title or description', () {
    expect(const TaskFilter(query: 'DENTIST').apply(tasks).map((e) => e.id), [
      'b',
    ]);
  });

  test('groups into Today / Tomorrow / This week sections', () {
    final sorted = const TaskFilter().apply(tasks);
    final groups = TaskSection.group(sorted, DateTime(2026, 5, 1, 15));
    expect(groups.keys, [
      TaskSection.today,
      TaskSection.tomorrow,
      TaskSection.later,
    ]);
    expect(groups[TaskSection.today]!.map((e) => e.id), ['b', 'a']);
  });

  test('isOverdue only for incomplete past tasks', () {
    final now = DateTime(2026, 5, 3);
    expect(t('x', may1).isOverdue(now), isTrue);
    expect(t('x', may1, done: true).isOverdue(now), isFalse);
    expect(t('x', DateTime(2026, 5, 3)).isOverdue(now), isFalse);
  });
}
