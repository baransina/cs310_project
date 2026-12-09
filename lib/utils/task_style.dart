import 'package:flutter/material.dart';

class TaskColors {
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

class TaskText {
  static const TextStyle title = TextStyle(
      fontSize: 26, fontWeight: FontWeight.bold, color: TaskColors.textDark);
  static const TextStyle section = TextStyle(
      fontSize: 16, fontWeight: FontWeight.bold, color: TaskColors.textDark);
  static const TextStyle label = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w600, color: TaskColors.textGrey);
  static const TextStyle cardTitle = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w600, color: TaskColors.textDark);
  static const TextStyle small =
      TextStyle(fontSize: 13, color: TaskColors.textGrey);
  static const TextStyle body =
      TextStyle(fontSize: 15, color: TaskColors.textDark, height: 1.4);
  static const TextStyle error = TextStyle(fontSize: 12, color: TaskColors.red);
}

class TaskSpacing {
  static const double xs = 4, sm = 8, md = 16, lg = 24;
  static const double page = 20, radius = 14;
}

BoxDecoration taskBoxStyle({Color border = TaskColors.border}) => BoxDecoration(
      color: TaskColors.card,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(TaskSpacing.radius),
    );

ButtonStyle taskButtonStyle({bool filled = true}) => ElevatedButton.styleFrom(
      backgroundColor: filled ? TaskColors.primary : TaskColors.card,
      foregroundColor: filled ? Colors.white : TaskColors.textDark,
      padding: const EdgeInsets.symmetric(vertical: TaskSpacing.md),
    );

const List<String> _taskDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _taskMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String taskTwoDigits(int n) => n < 10 ? '0$n' : '$n';

String taskFormatDueDate(DateTime d) =>
    '${_taskDays[d.weekday - 1]}, ${_taskMonths[d.month - 1]} ${d.day} · '
    '${taskTwoDigits(d.hour)}:${taskTwoDigits(d.minute)}';

String taskDaysLeftText(int days) {
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Today';
  return days == 1 ? '1 day' : '$days days';
}
