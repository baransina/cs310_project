import 'package:flutter/material.dart';

import '../models/task.dart';
import '../utils/task_style.dart';

class TaskOptionGroup extends StatelessWidget {
  const TaskOptionGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final String? selected;
  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: TaskSpacing.sm,
      runSpacing: TaskSpacing.sm,
      children: [
        for (final option in options)
          ElevatedButton(
            onPressed: () => onSelect(option),
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor:
                  option == selected ? TaskColors.primary : TaskColors.card,
              foregroundColor:
                  option == selected ? Colors.white : TaskColors.textDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(TaskSpacing.radius),
                side: const BorderSide(color: TaskColors.border),
              ),
            ),
            child: Text(option),
          ),
      ],
    );
  }
}

class TaskDueTag extends StatelessWidget {
  const TaskDueTag({super.key, required this.daysLeft});
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final color = TaskColors.due(daysLeft);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: TaskSpacing.sm, vertical: TaskSpacing.xs),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(TaskSpacing.sm),
      ),
      child: Text(taskDaysLeftText(daysLeft),
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDelete,
  });

  final Task task;
  final void Function() onTap;
  final void Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    return Card(
      elevation: 0,
      color: TaskColors.card,
      margin: const EdgeInsets.only(bottom: TaskSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaskSpacing.radius),
        side: const BorderSide(color: TaskColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: done
            ? const Icon(Icons.check_circle, color: TaskColors.green)
            : Icon(Icons.circle,
                size: 12, color: TaskColors.priority(task.priority)),
        title: Text(task.title,
            style: done
                ? TaskText.cardTitle.copyWith(color: TaskColors.textGrey)
                : TaskText.cardTitle),
        subtitle: Text(
          done
              ? task.courseCode
              : '${task.courseCode} · ${task.type} · ${task.priority}',
          style: TaskText.small,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!done) TaskDueTag(daysLeft: task.daysLeft),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              color: TaskColors.textGrey,
            ),
          ],
        ),
      ),
    );
  }
}

class TaskStateMessage extends StatelessWidget {
  const TaskStateMessage({
    super.key,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(TaskSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: TaskColors.textGrey),
            const SizedBox(height: TaskSpacing.md),
            Text(text, textAlign: TextAlign.center, style: TaskText.body),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: TaskSpacing.md),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

Widget taskFieldLabel(String text) => Padding(
      padding: const EdgeInsets.only(top: TaskSpacing.lg, bottom: TaskSpacing.sm),
      child: Text(text, style: TaskText.label),
    );

Widget taskErrorLine(String? error) => error == null
    ? const SizedBox.shrink()
    : Padding(
        padding: const EdgeInsets.only(top: TaskSpacing.xs),
        child: Text(error, style: TaskText.error),
      );
