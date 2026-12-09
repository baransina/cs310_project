const List<String> myCourses = ['CS310', 'CS303', 'MATH204', 'SPS102'];

const List<String> campusLocations = [
  'Library · Floor 1',
  'Library · Floor 2',
  'FENS G032',
  'FENS L045',
  'IC · Room 1',
  'SL Building · 1022',
  'UC · Study Area',
];

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');

String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String formatDay(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = (day.difference(today).inHours / 24).round();
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff > 1 && diff < 7) return _weekdays[d.weekday - 1];
  return '${_months[d.month - 1]} ${d.day}';
}
