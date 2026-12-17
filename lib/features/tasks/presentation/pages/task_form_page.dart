import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/task.dart';
import '../bloc/tasks_bloc.dart';
import '../widgets/priority_chip.dart';

/// Opens the create form, or the edit form when [task] is given.
Future<void> openTaskForm(
  BuildContext context, {
  Task? task,
  DateTime? initialDate,
}) {
  final bloc = context.read<TasksBloc>();
  return Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: task == null,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: TaskFormPage(task: task, initialDate: initialDate),
      ),
    ),
  );
}

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({super.key, this.task, this.initialDate});

  final Task? task;
  final DateTime? initialDate;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _description = TextEditingController(
    text: widget.task?.description,
  );
  late DateTime _dueDate =
      widget.task?.dueDate ??
      AppDateUtils.dateOnly(widget.initialDate ?? DateTime.now());
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  late bool _completed = widget.task?.isCompleted ?? false;

  bool get _isEdit => widget.task != null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<TasksBloc>();
    final task = Task(
      id: widget.task?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      dueDate: _dueDate,
      priority: _priority,
      isCompleted: _completed,
      createdAt: widget.task?.createdAt,
    );
    bloc.add(_isEdit ? TaskUpdated(task) : TaskAdded(task));
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${widget.task!.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      context.read<TasksBloc>().add(TaskDeleted(widget.task!));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(_isEdit ? 'Edit task' : 'New task'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline, color: AppColors.danger),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              LabeledField(
                label: 'Title',
                child: TextFormField(
                  controller: _title,
                  autofocus: !_isEdit,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Prepare team meeting',
                    counterText: '',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a title'
                      : null,
                ),
              ),
              const SizedBox(height: 18),
              LabeledField(
                label: 'Description',
                child: TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Add some details (optional)',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              LabeledField(
                label: 'Due date',
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    child: Text(
                      AppDateUtils.long(_dueDate),
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              LabeledField(
                label: 'Priority',
                child: Row(
                  children: [
                    for (final p in TaskPriority.values) ...[
                      Expanded(child: _priorityOption(p)),
                      if (p != TaskPriority.values.last)
                        const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
              if (_isEdit) ...[
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SwitchListTile(
                    value: _completed,
                    onChanged: (v) => setState(() => _completed = v),
                    title: const Text(
                      'Completed',
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _save,
                child: Text(_isEdit ? 'Save changes' : 'Add task'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priorityOption(TaskPriority p) {
    final selected = _priority == p;
    final color = priorityColor(p);
    return Semantics(
      selected: selected,
      button: true,
      label: '${p.label} priority',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _priority = p),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            p.label,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
