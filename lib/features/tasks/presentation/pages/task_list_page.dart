import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/entities/task_section.dart';
import '../bloc/tasks_bloc.dart';
import '../widgets/empty_tasks.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/task_tile.dart';
import '../widgets/tasks_header.dart';
import 'task_form_page.dart';

class TaskListPage extends StatelessWidget {
  const TaskListPage({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<AuthBloc>().add(const SignOutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TasksBloc>();
    final email = context.select((AuthBloc b) => b.state.user?.email ?? '');

    return BlocBuilder<TasksBloc, TasksState>(
      builder: (context, state) {
        final filter = state.filter;
        return Column(
          children: [
            TasksHeader(
              email: email,
              filterActive: filter.isActive,
              onSearchChanged: (q) =>
                  bloc.add(TasksFilterChanged(filter.copyWith(query: q))),
              onFilterTap: () async {
                final result = await showFilterSheet(context, state.filter);
                if (result != null) bloc.add(TasksFilterChanged(result));
              },
              onSignOut: () => _confirmSignOut(context),
            ),
            if (filter.isActive) _ActiveFilters(filter: filter),
            Expanded(child: _body(context, state)),
          ],
        );
      },
    );
  }

  Widget _body(BuildContext context, TasksState state) {
    switch (state.status) {
      case TasksStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case TasksStatus.failure when state.tasks.isEmpty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off,
                  size: 56,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 12),
                Text(
                  state.errorMessage ?? 'Could not load tasks.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<TasksBloc>().add(
                    const TasksSubscriptionRequested(),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      default:
        final visible = state.visibleTasks;
        if (visible.isEmpty) {
          return EmptyTasks(
            filtered:
                state.filter.isActive || state.filter.query.trim().isNotEmpty,
          );
        }
        final sections = TaskSection.group(visible, DateTime.now());
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            for (final entry in sections.entries) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 0, 10),
                child: Text(
                  entry.key.label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              for (final task in entry.value) TaskTileFor(task: task),
            ],
          ],
        );
    }
  }
}

/// [TaskTile] wired to the [TasksBloc].
class TaskTileFor extends StatelessWidget {
  const TaskTileFor({super.key, required this.task});
  final Task task;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TasksBloc>();
    return TaskTile(
      task: task,
      onToggle: () => bloc.add(TaskCompletionToggled(task)),
      onTap: () => openTaskForm(context, task: task),
      onDelete: () => bloc.add(TaskDeleted(task)),
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({required this.filter});
  final TaskFilter filter;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TasksBloc>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (filter.status != TaskStatusFilter.all)
            InputChip(
              label: Text(filter.status.label),
              onDeleted: () => bloc.add(
                TasksFilterChanged(
                  filter.copyWith(status: TaskStatusFilter.all),
                ),
              ),
            ),
          if (filter.priority != null)
            InputChip(
              label: Text('${filter.priority!.label} priority'),
              onDeleted: () => bloc.add(
                TasksFilterChanged(filter.copyWith(clearPriority: true)),
              ),
            ),
        ],
      ),
    );
  }
}
