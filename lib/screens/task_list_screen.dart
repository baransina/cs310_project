import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/task_style.dart';
import '../utils/task_constants.dart';
import '../widgets/task_widgets.dart';
import 'add_edit_task_screen.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  void _open(BuildContext context, Widget screen) => Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _delete(BuildContext context, Task task) async {
    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await provider.deleteTask(task);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('"${task.title}" deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await provider.restoreTask(task);
              } catch (_) {
                messenger.showSnackBar(const SnackBar(
                    content: Text('Could not restore the task.')));
              }
            },
          ),
        ));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Could not delete the task. Please try again.')));
    }
  }

  Widget _card(BuildContext context, Task t) => TaskCard(
        key: ValueKey(t.id),
        task: t,
        onTap: () => _open(context, TaskDetailScreen(taskId: t.id)),
        onDelete: () => _delete(context, t),
      );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: TaskColors.background,
        title: const Text('Tasks', style: TaskText.title),
      ),
      body: _body(context, provider),
      floatingActionButton: provider.isSignedIn
          ? FloatingActionButton(
              onPressed: () => _open(context, const AddEditTaskScreen()),
              backgroundColor: TaskColors.primary,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _body(BuildContext context, TaskProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return TaskStateMessage(
        icon: Icons.error_outline,
        text: provider.error!,
        actionLabel: 'Try again',
        onAction: provider.retry,
      );
    }
    if (!provider.isSignedIn) {
      return const TaskStateMessage(
          icon: Icons.lock_outline, text: 'Please sign in to see your tasks.');
    }
    if (provider.tasks.isEmpty) {
      return const TaskStateMessage(
        icon: Icons.inbox_outlined,
        text: 'You have no tasks yet.\nTap + to add your first one.',
      );
    }

    final active = provider.activeTasks;
    final completed = provider.completedTasks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          TaskSpacing.page, TaskSpacing.sm, TaskSpacing.page, 80),
      children: [
        TaskOptionGroup(
          options: const ['All', ...taskCourses],
          selected: provider.filter,
          onSelect: provider.setFilter,
        ),
        const SizedBox(height: TaskSpacing.md),
        if (active.isEmpty)
          Padding(
            padding: const EdgeInsets.all(TaskSpacing.lg),
            child: Text(
              completed.isEmpty
                  ? 'No tasks for this course. Tap + to add one.'
                  : 'All done here!',
              textAlign: TextAlign.center,
              style: TaskText.small,
            ),
          ),
        for (final t in active) _card(context, t),
        if (completed.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: TaskSpacing.sm),
            child:
                Text('Completed (${completed.length})', style: TaskText.section),
          ),
        for (final t in completed) _card(context, t),
      ],
    );
  }
}
