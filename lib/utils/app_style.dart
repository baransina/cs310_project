import 'package:flutter/material.dart';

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

class AppText {
  static const TextStyle title = TextStyle(
      fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark);
  static const TextStyle section = TextStyle(
      fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark);
  static const TextStyle label = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textGrey);
  static const TextStyle cardTitle = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textDark);
  static const TextStyle small =
      TextStyle(fontSize: 13, color: AppColors.textGrey);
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
const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String twoDigits(int n) => n < 10 ? '0$n' : '$n';

String formatDueDate(DateTime d) =>
    '${_days[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day} · '
    '${twoDigits(d.hour)}:${twoDigits(d.minute)}';

String daysLeftText(int days) {
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Today';
  return days == 1 ? '1 day' : '$days days';
}
