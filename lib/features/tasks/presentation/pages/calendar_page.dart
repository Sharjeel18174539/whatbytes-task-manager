import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/task_filter.dart';
import '../bloc/tasks_bloc.dart';
import 'task_form_page.dart';
import 'task_list_page.dart';

/// Pick a day to see the tasks due on it.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _selected = AppDateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: BlocBuilder<TasksBloc, TasksState>(
        builder: (context, state) {
          final tasks = const TaskFilter()
              .apply(state.tasks)
              .where((t) => AppDateUtils.isSameDay(t.dueDate, _selected))
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            children: [
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: CalendarDatePicker(
                  initialDate: _selected,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  onDateChanged: (d) => setState(() => _selected = d),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppDateUtils.long(_selected),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        openTaskForm(context, initialDate: _selected),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (tasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Nothing due on this day.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                for (final t in tasks) TaskTileFor(task: t),
            ],
          );
        },
      ),
    );
  }
}
