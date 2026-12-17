import 'task.dart';

enum TaskSection {
  earlier('Earlier'),
  today('Today'),
  tomorrow('Tomorrow'),
  thisWeek('This week'),
  later('Later');

  const TaskSection(this.label);
  final String label;

  static TaskSection of(DateTime due, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(due.year, due.month, due.day);
    final diff = day.difference(today).inDays;
    if (diff < 0) return TaskSection.earlier;
    if (diff == 0) return TaskSection.today;
    if (diff == 1) return TaskSection.tomorrow;
    if (diff < 7) return TaskSection.thisWeek;
    return TaskSection.later;
  }

  /// Groups already-sorted tasks into sections, keeping their order.
  static Map<TaskSection, List<Task>> group(List<Task> tasks, DateTime now) {
    final map = <TaskSection, List<Task>>{};
    for (final t in tasks) {
      map.putIfAbsent(of(t.dueDate, now), () => []).add(t);
    }
    return {
      for (final s in TaskSection.values)
        if (map[s] != null) s: map[s]!,
    };
  }
}
