import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/deadline_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var todayTasks = [
    {
      'id': '1',
      'title': 'Project prototype',
      'course': 'CS310',
      'priority': 'High',
      'color': AppColors.red,
    },
    {
      'id': '2',
      'title': 'Quiz 3 revision',
      'course': 'CS303',
      'priority': 'Medium',
      'color': AppColors.orange,
    },
  ];

  void _removeTask(String id) {
    setState(() {
      todayTasks.removeWhere((task) => task['id'] == id);
    });
  }

  String _formatCountdown(DateTime dueDate) {
    final diff = dueDate.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    final days = diff.inDays.toString().padLeft(2, '0');
    final hours = (diff.inHours % 24).toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    return '${days}d ${hours}h ${minutes}m';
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

  @override
  Widget build(BuildContext context) {
    final deadlineProvider = context.watch<DeadlineProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final user = context.watch<AppAuthProvider>().user;
    final next = deadlineProvider.nextDeadline;
    final selectedPriority = settingsProvider.selectedPriority;

    final filteredTodayTasks = selectedPriority == 'All'
        ? todayTasks
        : todayTasks
        .where((t) => t['priority'] == selectedPriority)
        .toList();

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
                        user == null || user.name.trim().isEmpty
                          ? 'Student'
                          : user.name.trim().split(' ').first,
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
                            onTap: () => deadlineProvider.updateProgress(
                              next.id,
                              next.progress + 10,
                            ),
                            child: Text(
                              '+10% progress',
                              style: AppText.small.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Firestore Deadlines Listesi (Sola kaydırarak silme)
              if (deadlineProvider.deadlines.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text('Upcoming Deadlines (Cloud)', style: AppText.section),
                const SizedBox(height: AppSpacing.sm),
                ...deadlineProvider.deadlines.map(
                      (d) => Dismissible(
                    key: Key('fs_${d.id}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => deadlineProvider.deleteDeadline(d.id),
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
                        leading: const Icon(
                          Icons.cloud_done_outlined,
                          color: AppColors.primary,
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

              // Today + SharedPreferences Öncelik Filtresi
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
              ...filteredTodayTasks.map(
                    (task) => Dismissible(
                  key: Key(task['id'] as String),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) => _removeTask(task['id'] as String),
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
                      leading: const Icon(
                        Icons.circle_outlined,
                        color: AppColors.textGrey,
                      ),
                      title: Text(
                        task['title'] as String,
                        style: AppText.cardTitle,
                      ),
                      subtitle: Text(
                        '${task['course']} • ${task['priority']} priority',
                        style: AppText.small,
                      ),
                      trailing: Icon(
                        Icons.circle,
                        size: 12,
                        color: task['color'] as Color,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Upcoming session', style: AppText.section),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CS310 Focus Session',
                          style: AppText.cardTitle.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Library F2 • 14:00 • 4/6 seats',
                          style: AppText.small,
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius,
                          ),
                        ),
                      ),
                      onPressed: () {},
                      child: const Text('Going'),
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