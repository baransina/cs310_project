import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/deadline_model.dart';
import '../../models/event_model.dart';
import '../../models/task.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deadline_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedDeadlineId;

  String _formatCountdown(DateTime dueDate) {
    final diff = dueDate.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    final days = diff.inDays.toString().padLeft(2, '0');
    final hours = (diff.inHours % 24).toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    return '${days}d ${hours}h ${minutes}m';
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppColors.red;
      case 'medium':
        return AppColors.orange;
      default:
        return AppColors.primary;
    }
  }

  String _formatEventMeta(EventModel event) {
    final hour = event.dateTime.hour.toString().padLeft(2, '0');
    final minute = event.dateTime.minute.toString().padLeft(2, '0');
    final date = '${event.dateTime.day}/${event.dateTime.month}';
    return '${event.location} • $date $hour:$minute • ${event.seatsTaken}/${event.maxParticipants} seats';
  }

  Future<void> _showAddDeadlineDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final courseController = TextEditingController(text: 'CS310');
    int daysAhead = 2;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Deadline'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: courseController,
                decoration: const InputDecoration(
                  labelText: 'Course Code (e.g. CS310)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title (e.g. Step 3 Submission)',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Due in:'),
                  DropdownButton<int>(
                    value: daysAhead,
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('1 day')),
                      DropdownMenuItem(value: 2, child: Text('2 days')),
                      DropdownMenuItem(value: 5, child: Text('5 days')),
                      DropdownMenuItem(value: 10, child: Text('10 days')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => daysAhead = val);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final title = titleController.text.trim();
                final course = courseController.text.trim();
                if (title.isEmpty || course.isEmpty) return;

                await context.read<DeadlineProvider>().addDeadline(
                  title: title,
                  courseCode: course.toUpperCase(),
                  dueDate: DateTime.now().add(Duration(days: daysAhead)),
                  progress: 10,
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleTaskCompleted(
      BuildContext context,
      TaskProvider taskProvider,
      Task task,
      ) async {
    final completed = task.copyWith(isCompleted: true, progress: 100);
    await taskProvider.updateTask(completed);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Completed "${task.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => taskProvider.updateTask(task),
        ),
      ),
    );
  }

  Future<void> _handleEventAction(
      BuildContext context,
      EventProvider eventProvider,
      EventModel event,
      ) async {
    final isJoined = eventProvider.isJoined(event);
    final error = isJoined
        ? await eventProvider.leave(event)
        : await eventProvider.join(event);

    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadlineProvider = context.watch<DeadlineProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final eventProvider = context.watch<EventProvider>();
    final user = context.watch<AppAuthProvider>().user;

    final displayName = (user == null || user.name.trim().isEmpty)
        ? 'Student'
        : user.name.trim().split(' ').first;

    DeadlineModel? next = deadlineProvider.nextDeadline;
    if (_selectedDeadlineId != null) {
      final selected = deadlineProvider.deadlines
          .where((d) => d.id == _selectedDeadlineId);
      if (selected.isNotEmpty) {
        next = selected.first;
      }
    }

    final selectedPriority = settingsProvider.selectedPriority;

    final filteredTodayTasks = selectedPriority == 'All'
        ? taskProvider.activeTasks
        : taskProvider.activeTasks
        .where((t) =>
    t.priority.toLowerCase() == selectedPriority.toLowerCase())
        .toList();

    final EventModel? upcomingEvent = eventProvider.nextJoinedEvent ??
        (eventProvider.events.isNotEmpty ? eventProvider.events.first : null);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Good morning,', style: AppText.label),
                      Text(
                        displayName,
                        style: AppText.title.copyWith(fontSize: 28),
                      ),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 24,
                    backgroundImage:
                    AssetImage('assets/images/profile_avatar.png'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Canlı Firestore Next Deadline Kartı
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.page),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C28),
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                ),
                child: deadlineProvider.isLoading
                    ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            next != null
                                ? 'NEXT DEADLINE • ${next.courseCode} ${next.title.toUpperCase()}'
                                : 'NO UPCOMING DEADLINES',
                            style: AppText.label.copyWith(
                              fontSize: 12,
                              color: AppColors.textGrey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: Colors.white,
                            size: 22,
                          ),
                          tooltip: 'Add Deadline',
                          onPressed: () =>
                              _showAddDeadlineDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      next != null
                          ? _formatCountdown(next.dueDate)
                          : 'Tap + to add',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LinearProgressIndicator(
                      value: next != null ? next.progress / 100 : 0.0,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          next != null
                              ? '${next.progress}% done'
                              : 'Synced with Firestore',
                          style: AppText.small.copyWith(
                            color: AppColors.textGrey,
                          ),
                        ),
                        if (next != null && next.progress < 100)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () async {
                              final targetId = next!.id;
                              final newProgress = next.progress + 10;
                              final ok =
                              await deadlineProvider.updateProgress(
                                targetId,
                                newProgress,
                              );
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      deadlineProvider.errorMessage ??
                                          'Progress güncellenemedi',
                                    ),
                                  ),
                                );
                              } else if (newProgress >= 100 && mounted) {
                                setState(() {
                                  if (_selectedDeadlineId == targetId) {
                                    _selectedDeadlineId = null;
                                  }
                                });
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                '+10% progress',
                                style: AppText.small.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Firestore Deadlines Listesi (Tıklayarak seçme + Sola kaydırarak silme)
              if (deadlineProvider.deadlines.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text('Upcoming Deadlines (Cloud)', style: AppText.section),
                const SizedBox(height: AppSpacing.sm),
                ...deadlineProvider.deadlines.map(
                      (d) => Dismissible(
                    key: Key('fs_${d.id}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) {
                      if (_selectedDeadlineId == d.id) {
                        setState(() => _selectedDeadlineId = null);
                      }
                      deadlineProvider.deleteDeadline(d.id);
                    },
                    background: Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: BorderRadius.circular(AppSpacing.radius),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.page,
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: Card(
                      elevation: 0,
                      color: AppColors.card,
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      shape: appCardShape(),
                      child: ListTile(
                        onTap: () {
                          setState(() {
                            _selectedDeadlineId = d.id;
                          });
                        },
                        leading: Icon(
                          d.progress >= 100
                              ? Icons.check_circle
                              : Icons.cloud_done_outlined,
                          color: d.progress >= 100
                              ? Colors.green
                              : AppColors.primary,
                        ),
                        title: Text(d.title, style: AppText.cardTitle),
                        subtitle: Text(
                          '${d.courseCode} • ${d.progress}% done',
                          style: AppText.small,
                        ),
                        trailing: Text(
                          '${d.dueDate.day}/${d.dueDate.month}',
                          style: AppText.label,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              // Canlı Today Tasks + SharedPreferences Öncelik Filtresi
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Today', style: AppText.section),
                  Row(
                    children: ['All', 'High', 'Medium'].map((priority) {
                      final isSelected = selectedPriority == priority;
                      return Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ChoiceChip(
                          label: Text(
                            priority,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textGrey,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.card,
                          onSelected: (_) =>
                              settingsProvider.setPriority(priority),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (taskProvider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (filteredTodayTasks.isEmpty)
                Card(
                  elevation: 0,
                  color: AppColors.card,
                  shape: appCardShape(),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Center(
                      child: Text(
                        selectedPriority == 'All'
                            ? 'No active tasks. Add one from the Tasks tab!'
                            : 'No $selectedPriority priority tasks.',
                        style: AppText.small,
                      ),
                    ),
                  ),
                )
              else
                ...filteredTodayTasks.map(
                      (task) => Dismissible(
                    key: Key('task_${task.id}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) {
                      taskProvider.deleteTask(task);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Deleted "${task.title}"'),
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () => taskProvider.restoreTask(task),
                          ),
                        ),
                      );
                    },
                    background: Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: BorderRadius.circular(AppSpacing.radius),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.page,
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: Card(
                      elevation: 0,
                      color: AppColors.card,
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      shape: appCardShape(),
                      child: ListTile(
                        leading: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.circle_outlined,
                            color: AppColors.textGrey,
                          ),
                          onPressed: () => _toggleTaskCompleted(
                            context,
                            taskProvider,
                            task,
                          ),
                        ),
                        title: Text(
                          task.title,
                          style: AppText.cardTitle,
                        ),
                        subtitle: Text(
                          '${task.courseCode} • ${task.priority} priority',
                          style: AppText.small,
                        ),
                        trailing: Icon(
                          Icons.circle,
                          size: 12,
                          color: _priorityColor(task.priority),
                        ),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.lg),

              // Canlı Upcoming Session Kartı (EventProvider)
              Text('Upcoming session', style: AppText.section),
              const SizedBox(height: AppSpacing.md),
              if (eventProvider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (upcomingEvent == null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                  ),
                  child: Text(
                    'No upcoming study sessions yet. Create one in Events!',
                    style: AppText.small.copyWith(color: AppColors.primary),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${upcomingEvent.courseCode} • ${upcomingEvent.title}',
                              style: AppText.cardTitle.copyWith(
                                color: AppColors.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _formatEventMeta(upcomingEvent),
                              style: AppText.small,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: eventProvider.isJoined(upcomingEvent)
                              ? Colors.white
                              : AppColors.primary,
                          foregroundColor: eventProvider.isJoined(upcomingEvent)
                              ? AppColors.primary
                              : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radius,
                            ),
                          ),
                        ),
                        onPressed: eventProvider.isHost(upcomingEvent) ||
                            (!eventProvider.isJoined(upcomingEvent) &&
                                upcomingEvent.isFull)
                            ? null
                            : () => _handleEventAction(
                          context,
                          eventProvider,
                          upcomingEvent,
                        ),
                        child: Text(
                          eventProvider.isHost(upcomingEvent)
                              ? 'Host'
                              : eventProvider.isJoined(upcomingEvent)
                              ? 'Joined'
                              : upcomingEvent.isFull
                              ? 'Full'
                              : 'Join',
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}