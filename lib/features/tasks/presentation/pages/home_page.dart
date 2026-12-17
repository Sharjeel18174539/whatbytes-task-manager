import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../bloc/tasks_bloc.dart';
import 'calendar_page.dart';
import 'task_form_page.dart';
import 'task_list_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<TasksBloc>(param1: userId)
            ..add(const TasksSubscriptionRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TasksBloc, TasksState>(
          listenWhen: (p, c) =>
              c.errorMessage != null &&
              p.errorMessage != c.errorMessage &&
              c.tasks.isNotEmpty,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.danger,
                  content: Text(state.errorMessage!),
                ),
              );
          },
        ),
        BlocListener<TasksBloc, TasksState>(
          listenWhen: (p, c) =>
              c.lastDeleted != null && p.lastDeleted != c.lastDeleted,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('"${state.lastDeleted!.title}" deleted'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => context.read<TasksBloc>().add(
                      const TaskDeletionUndone(),
                    ),
                  ),
                ),
              );
          },
        ),
      ],
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: const [TaskListPage(), CalendarPage()],
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Add task',
          elevation: 6,
          onPressed: () => openTaskForm(context),
          child: const Icon(Icons.edit_note_rounded, size: 28),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomAppBar(
          color: Colors.white,
          elevation: 8,
          height: 64,
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavIcon(
                icon: Icons.format_list_bulleted_rounded,
                tooltip: 'Tasks',
                selected: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              const SizedBox(width: 48),
              _NavIcon(
                icon: Icons.calendar_today_outlined,
                tooltip: 'Calendar',
                selected: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(
        icon,
        color: selected ? AppColors.primary : AppColors.textMuted,
        size: 26,
      ),
    );
  }
}
