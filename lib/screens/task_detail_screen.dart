import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/app_style.dart';
import '../utils/constants.dart';
import 'add_edit_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  double? _dragProgress;

  Future<void> _update(Task updated, {String? message}) async {
    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await provider.updateTask(updated);
      if (message != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Could not update the task. Please try again.')));
    }
  }

  void _openEdit(Task task) => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AddEditTaskScreen(existingTask: task),
        ),
      );

  Widget countdownBox(int value, String unit) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: boxStyle(),
          child: Column(
            children: [
              Text(twoDigits(value),
                  style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.bold)),
              Text(unit, style: AppText.small),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final task = context.watch<TaskProvider>().taskById(widget.taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.background),
        body: const Center(
          child: Text('This task no longer exists.', style: AppText.body),
        ),
      );
    }

    Duration left = task.dueDate.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;
    final done = task.isCompleted;
    final progress = _dragProgress ?? task.progress.toDouble();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Tasks'),
        actions: [
          TextButton(onPressed: () => _openEdit(task), child: const Text('Edit'))
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                Chip(
                    label: Text(
                        '${task.courseCode} · ${task.type}'.toUpperCase())),
                Chip(
                  label: Text(task.priority.toUpperCase(),
                      style: TextStyle(
                          color: AppColors.priority(task.priority),
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(task.title, style: AppText.title),
            Text(formatDueDate(task.dueDate), style: AppText.small),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                countdownBox(left.inDays, 'DAYS'),
                countdownBox(left.inHours % 24, 'HRS'),
                countdownBox(left.inMinutes % 60, 'MIN'),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                const Expanded(child: Text('Progress', style: AppText.section)),
                Text('${progress.toInt()}%', style: AppText.section),
              ],
            ),
            Slider(
              value: progress,
              min: 0,
              max: 100,
              divisions: 20,
              label: '${progress.toInt()}%',
              onChanged:
                  done ? null : (v) => setState(() => _dragProgress = v),
              onChangeEnd: done
                  ? null
                  : (v) async {
                      await _update(task.copyWith(progress: v.toInt()));
                      if (mounted) setState(() => _dragProgress = null);
                    },
            ),
            if (task.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Text(task.description, style: AppText.body),
              ),
            ElevatedButton(
              onPressed: task.progress == 0 && !done
                  ? () => _update(task.copyWith(progress: 10),
                      message: 'Good luck! Progress set to 10%')
                  : null,
              style: mainButtonStyle(filled: false),
              child: Text(task.progress == 0 ? 'I started' : 'Started'),
            ),
            const SizedBox(height: AppSpacing.sm),
            ElevatedButton(
              onPressed: () => _update(
                task.copyWith(
                    isCompleted: !done, progress: done ? task.progress : 100),
                message: done ? 'Task marked as not done' : 'Task marked as done',
              ),
              style: mainButtonStyle(filled: !done),
              child: Text(done ? 'Mark as not done' : 'Mark as done'),
            ),
            const SizedBox(height: AppSpacing.md),
            if (currentNagLevel == 'Harassment' && !done)
              const Text('No snooze available in Harassment Mode.',
                  textAlign: TextAlign.center, style: AppText.small),
          ],
        ),
      ),
    );
  }
}
