import 'package:flutter/material.dart';

import '../models/task.dart';
import '../utils/app_style.dart';

class OptionGroup extends StatelessWidget {
  const OptionGroup({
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
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final option in options)
          ElevatedButton(
            onPressed: () => onSelect(option),
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor:
                  option == selected ? AppColors.primary : AppColors.card,
              foregroundColor:
                  option == selected ? Colors.white : AppColors.textDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            child: Text(option),
          ),
      ],
    );
  }
}

class DueTag extends StatelessWidget {
  const DueTag({super.key, required this.daysLeft});
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.due(daysLeft);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Text(daysLeftText(daysLeft),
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
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: done
            ? const Icon(Icons.check_circle, color: AppColors.green)
            : Icon(Icons.circle,
                size: 12, color: AppColors.priority(task.priority)),
        title: Text(task.title,
            style: done
                ? AppText.cardTitle.copyWith(color: AppColors.textGrey)
                : AppText.cardTitle),
        subtitle: Text(
          done
              ? task.courseCode
              : '${task.courseCode} · ${task.type} · ${task.priority}',
          style: AppText.small,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!done) DueTag(daysLeft: task.daysLeft),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              color: AppColors.textGrey,
            ),
          ],
        ),
      ),
    );
  }
}

class StateMessage extends StatelessWidget {
  const StateMessage({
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textGrey),
            const SizedBox(height: AppSpacing.md),
            Text(text, textAlign: TextAlign.center, style: AppText.body),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

Widget fieldLabel(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(text, style: AppText.label),
    );

Widget errorLine(String? error) => error == null
    ? const SizedBox.shrink()
    : Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Text(error, style: AppText.error),
      );
