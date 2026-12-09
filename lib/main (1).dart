import 'package:flutter/material.dart';


void main() => runApp(const CampusConnectApp());

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CampusConnect',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const TaskListScreen(),
    );
  }
}


class Task {
  final String id, title, courseCode, type, priority, description;
  final DateTime dueDate;
  final bool isCompleted;
  final int progress;

  Task({
    required this.id,
    required this.title,
    required this.courseCode,
    required this.type,
    required this.priority,
    required this.description,
    required this.dueDate,
    this.isCompleted = false,
    this.progress = 0,
  });

 
  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(dueDate.year, dueDate.month, dueDate.day)
        .difference(today)
        .inDays;
  }

  
  Task copyWith({
    String? title,
    String? courseCode,
    String? type,
    String? priority,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
    int? progress,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      courseCode: courseCode ?? this.courseCode,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      progress: progress ?? this.progress,
    );
  }
}


final List<String> userCourses = ['CS310', 'CS303', 'MATH204', 'SPS102'];
final List<String> taskTypes = ['Project', 'Exam', 'Assignment'];
final List<String> priorities = ['Low', 'Medium', 'High'];
const String currentNagLevel = 'Harassment';


List<Task> createDummyTasks() {
  final n = DateTime.now();
  return [
    Task(id: 't1', title: 'Project prototype', courseCode: 'CS310',
        type: 'Project', priority: 'High',
        description: 'Login, task list and event feed screens in Flutter.',
        dueDate: DateTime(n.year, n.month, n.day + 2, 18), progress: 35),
    Task(id: 't2', title: 'Quiz 3', courseCode: 'CS303', type: 'Exam',
        priority: 'Medium', description: 'Chapters 4 and 5.',
        dueDate: DateTime(n.year, n.month, n.day + 6, 10)),
    Task(id: 't3', title: 'Homework 4', courseCode: 'MATH204',
        type: 'Assignment', priority: 'Low',
        description: 'Problems 1-12 from the textbook.',
        dueDate: DateTime(n.year, n.month, n.day + 12, 23)),
    Task(id: 't4', title: 'Reflection essay', courseCode: 'SPS102',
        type: 'Assignment', priority: 'Medium',
        description: '500 words about the field trip.',
        dueDate: DateTime(n.year, n.month, n.day - 1, 23),
        isCompleted: true, progress: 100),
  ];
}


class AppColors {
  static const Color primary = Color(0xFF3D5AFE);
  static const Color background = Color(0xFFF6F7FB);
  static const Color card = Colors.white;
  static const Color textDark = Color(0xFF1C1C28);
  static const Color textGrey = Color(0xFF7A7A8C);
  static const Color border = Color(0xFFE2E3EC);
  static const Color red = Color(0xFFE53935);
  static const Color orange = Color(0xFFFB8C00);
  static const Color green = Color(0xFF43A047);

  static Color priority(String p) =>
      p == 'High' ? red : (p == 'Medium' ? orange : green);

  static Color due(int days) => days < 3 ? red : (days < 7 ? orange : green);
}


  static const TextStyle title = TextStyle(
      fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark);
  static const TextStyle section = TextStyle(
      fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark);
  static const TextStyle label = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textGrey);
  static const TextStyle cardTitle = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textDark);
  static const TextStyle small = TextStyle(fontSize: 13, color: AppColors.textGrey);
  static const TextStyle body =
      TextStyle(fontSize: 15, color: AppColors.textDark, height: 1.4);
  static const TextStyle error = TextStyle(fontSize: 12, color: AppColors.red);
}


class AppSpacing {
  static const double xs = 4, sm = 8, md = 16, lg = 24;
  static const double page = 20, radius = 14;
}


BoxDecoration boxStyle({Color border = AppColors.border}) => BoxDecoration(
      color: AppColors.card,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(AppSpacing.radius),
    );

ButtonStyle mainButtonStyle({bool filled = true}) => ElevatedButton.styleFrom(
      backgroundColor: filled ? AppColors.primary : AppColors.card,
      foregroundColor: filled ? Colors.white : AppColors.textDark,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    );


const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];


String twoDigits(int n) => n < 10 ? '0$n' : '$n';


String formatDueDate(DateTime d) =>
    '${_days[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day} · '
    '${twoDigits(d.hour)}:${twoDigits(d.minute)}';


String daysLeftText(int days) {
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Today';
  return days == 1 ? '1 day' : '$days days';
}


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
            : Icon(Icons.circle, size: 12,
                color: AppColors.priority(task.priority)),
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


class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Task> tasks = createDummyTasks();
  String filter = 'All';

  
  void addTask(Task t) => setState(() => tasks = [...tasks, t]);

 
  void updateTask(Task t) => setState(
      () => tasks = tasks.map((x) => x.id == t.id ? t : x).toList());

  
  void removeTask(Task t) =>
      setState(() => tasks = tasks.where((x) => x.id != t.id).toList());

  
  void openScreen(Widget screen) => Navigator.push(
      context, MaterialPageRoute<void>(builder: (context) => screen));

  
  Widget card(Task t) => TaskCard(
        key: ValueKey(t.id),
        task: t,
        onTap: () =>
            openScreen(TaskDetailScreen(task: t, onChanged: updateTask)),
        onDelete: () => removeTask(t),
      );

 
  @override
  Widget build(BuildContext context) {
    final visible = filter == 'All'
        ? tasks
        : tasks.where((t) => t.courseCode == filter).toList();
    final active = visible.where((t) => !t.isCompleted).toList();
    active.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final completed = visible.where((t) => t.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Tasks', style: AppText.title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, 80),
        children: [
          OptionGroup(
            options: ['All', ...userCourses],
            selected: filter,
            onSelect: (f) => setState(() => filter = f),
          ),
          const SizedBox(height: AppSpacing.md),
          if (active.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text('No tasks here. Tap + to add one.',
                  textAlign: TextAlign.center, style: AppText.small),
            ),
          for (final t in active) card(t),
          if (completed.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text('Completed (${completed.length})',
                  style: AppText.section),
            ),
          for (final t in completed) card(t),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openScreen(AddEditTaskScreen(onSave: addTask)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}


class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({super.key, this.existingTask, required this.onSave});

  final Task? existingTask;
  final void Function(Task) onSave;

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
      course = t.courseCode;
      type = t.type;
      priority = t.priority;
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
      dueError = dueDate.isAfter(DateTime.now())
          ? null
          : 'Due date must be in the future';
    });
    return titleError == null && courseError == null && dueError == null;
  }

  
  void save() {
    if (!validate()) return;
    final old = widget.existingTask;
    final values = Task(
      id: old?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      courseCode: course!,
      type: type,
      priority: priority,
      description: _description.text.trim(),
      dueDate: dueDate,
      isCompleted: old?.isCompleted ?? false,
      progress: old?.progress ?? 0,
    );
    widget.onSave(values);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(isEditing ? 'Task updated' : 'Task saved'),
        content: Text('"${values.title}" is due ${formatDueDate(values.dueDate)}.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

 
  Widget slider(double value, double max, String label, void Function(double) set) {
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
        backgroundColor: AppColors.background,
        leadingWidth: 90,
        leading: TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        centerTitle: true,
        title: Text(isEditing ? 'Edit task' : 'New task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, 0, AppSpacing.page, AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            fieldLabel('Title'),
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
            fieldLabel('Course'),
            OptionGroup(
              options: userCourses,
              selected: course,
              onSelect: (c) => setState(() {
                course = c;
                courseError = null;
              }),
            ),
            errorLine(courseError),
            fieldLabel('Type'),
            OptionGroup(
              options: taskTypes,
              selected: type,
              onSelect: (t) => setState(() => type = t),
            ),
            fieldLabel('Due date'),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: boxStyle(
                  border: dueError == null ? AppColors.border : AppColors.red),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatDueDate(dueDate), style: AppText.cardTitle),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Days from today: ${days.toInt()}', style: AppText.small),
                  slider(days, 30, '${days.toInt()}', (v) => days = v),
                  Text('Hour: ${twoDigits(hour.toInt())}:00', style: AppText.small),
                  slider(hour, 23, '${twoDigits(hour.toInt())}:00', (v) => hour = v),
                ],
              ),
            ),
            errorLine(dueError),
            fieldLabel('Priority'),
            OptionGroup(
              options: priorities,
              selected: priority,
              onSelect: (p) => setState(() => priority = p),
            ),
            fieldLabel('Description'),
            TextField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                  hintText: 'Optional notes', border: OutlineInputBorder()),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: save,
              style: mainButtonStyle(),
              child: Text(isEditing ? 'Save changes' : 'Save task'),
            ),
          ],
        ),
      ),
    );
  }
}


class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.task, required this.onChanged});

  final Task task;
  final void Function(Task) onChanged;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task task;

  @override
  void initState() {
    super.initState();
    task = widget.task;
  }

  
  void change(Task updated) {
    setState(() => task = updated);
    widget.onChanged(updated);
  }

  
  void openEdit() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) =>
              AddEditTaskScreen(existingTask: task, onSave: change),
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
    Duration left = task.dueDate.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;
    final done = task.isCompleted;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Tasks'),
        actions: [TextButton(onPressed: openEdit, child: const Text('Edit'))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                Chip(label: Text('${task.courseCode} · ${task.type}'.toUpperCase())),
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
                Text('${task.progress}%', style: AppText.section),
              ],
            ),
            Slider(
              value: task.progress.toDouble(),
              min: 0,
              max: 100,
              divisions: 20,
              label: '${task.progress}%',
              onChanged: done
                  ? null
                  : (v) => change(task.copyWith(progress: v.toInt())),
            ),
            if (task.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Text(task.description, style: AppText.body),
              ),
            ElevatedButton(
              onPressed: task.progress == 0 && !done
                  ? () => change(task.copyWith(progress: 10))
                  : null,
              style: mainButtonStyle(filled: false),
              child: Text(task.progress == 0 ? 'I started' : 'Started'),
            ),
            const SizedBox(height: AppSpacing.sm),
            ElevatedButton(
              onPressed: () => change(task.copyWith(
                  isCompleted: !done, progress: done ? task.progress : 100)),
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
