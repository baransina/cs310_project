import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/task_style.dart';
import '../utils/task_constants.dart';
import '../widgets/task_widgets.dart';

class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({super.key, this.existingTask});

  final Task? existingTask;

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();

  String? course;
  String type = 'Assignment';
  String priority = 'Medium';

  double days = 1;
  double hour = 18;

  String? titleError, courseError, dueError;
  bool _saving = false;

  bool get isEditing => widget.existingTask != null;

  DateTime get dueDate {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + days.toInt(), hour.toInt());
  }

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    if (t != null) {
      _title.text = t.title;
      _description.text = t.description;
      course = taskCourses.contains(t.courseCode) ? t.courseCode : null;
      type = taskTypes.contains(t.type) ? t.type : type;
      priority = taskPriorities.contains(t.priority) ? t.priority : priority;
      days = t.daysLeft.clamp(0, 30).toDouble();
      hour = t.dueDate.hour.toDouble();
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  bool validate() {
    final title = _title.text.trim();
    setState(() {
      titleError = title.isEmpty
          ? 'Title is required'
          : (title.length < 3 ? 'Title must be at least 3 characters' : null);
      courseError = course == null ? 'Please select a course' : null;
      dueError =
          dueDate.isAfter(DateTime.now()) ? null : 'Due date must be in the future';
    });
    return titleError == null && courseError == null && dueError == null;
  }

  Future<void> save() async {
    if (_saving || !validate()) return;

    final old = widget.existingTask;
    final task = Task(
      id: old?.id ?? '',
      title: _title.text.trim(),
      courseCode: course!,
      type: type,
      priority: priority,
      description: _description.text.trim(),
      dueDate: dueDate,
      isCompleted: old?.isCompleted ?? false,
      progress: old?.progress ?? 0,
    );

    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      if (isEditing) {
        await provider.updateTask(task);
      } else {
        await provider.addTask(task);
      }
      messenger.showSnackBar(SnackBar(
        content: Text(isEditing
            ? 'Task updated'
            : '"${task.title}" saved · due ${taskFormatDueDate(task.dueDate)}'),
      ));
      navigator.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(const SnackBar(
          content: Text('Could not save the task. Please try again.')));
    }
  }

  Widget slider(
      double value, double max, String label, void Function(double) set) {
    return Slider(
      value: value,
      min: 0,
      max: max,
      divisions: max.toInt(),
      label: label,
      onChanged: (v) => setState(() {
        set(v);
        dueError = null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TaskColors.background,
        leadingWidth: 90,
        leading: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        centerTitle: true,
        title: Text(isEditing ? 'Edit task' : 'New task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            TaskSpacing.page, 0, TaskSpacing.page, TaskSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            taskFieldLabel('Title'),
            TextField(
              controller: _title,
              decoration: InputDecoration(
                hintText: 'e.g. Project prototype',
                border: const OutlineInputBorder(),
                errorText: titleError,
                suffix: IconButton(
                    onPressed: _title.clear, icon: const Icon(Icons.clear)),
              ),
              onChanged: (v) {
                if (titleError != null && v.trim().isNotEmpty) {
                  setState(() => titleError = null);
                }
              },
            ),
            taskFieldLabel('Course'),
            TaskOptionGroup(
              options: taskCourses,
              selected: course,
              onSelect: (c) => setState(() {
                course = c;
                courseError = null;
              }),
            ),
            taskErrorLine(courseError),
            taskFieldLabel('Type'),
            TaskOptionGroup(
              options: taskTypes,
              selected: type,
              onSelect: (t) => setState(() => type = t),
            ),
            taskFieldLabel('Due date'),
            Container(
              padding: const EdgeInsets.all(TaskSpacing.md),
              decoration: taskBoxStyle(
                  border: dueError == null ? TaskColors.border : TaskColors.red),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(taskFormatDueDate(dueDate), style: TaskText.cardTitle),
                  const SizedBox(height: TaskSpacing.sm),
                  Text('Days from today: ${days.toInt()}',
                      style: TaskText.small),
                  slider(days, 30, '${days.toInt()}', (v) => days = v),
                  Text('Hour: ${taskTwoDigits(hour.toInt())}:00',
                      style: TaskText.small),
                  slider(hour, 23, '${taskTwoDigits(hour.toInt())}:00',
                      (v) => hour = v),
                ],
              ),
            ),
            taskErrorLine(dueError),
            taskFieldLabel('Priority'),
            TaskOptionGroup(
              options: taskPriorities,
              selected: priority,
              onSelect: (p) => setState(() => priority = p),
            ),
            taskFieldLabel('Description'),
            TextField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                  hintText: 'Optional notes', border: OutlineInputBorder()),
            ),
            const SizedBox(height: TaskSpacing.lg),
            ElevatedButton(
              onPressed: _saving ? null : save,
              style: taskButtonStyle(),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(isEditing ? 'Save changes' : 'Save task'),
            ),
          ],
        ),
      ),
    );
  }
}
