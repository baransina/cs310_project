import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final String id;
  final String title;
  final String courseCode;
  final String type;
  final String priority;
  final String description;
  final DateTime dueDate;
  final bool isCompleted;
  final int progress;

  const Task({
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

  factory Task.fromMap(String id, Map<String, dynamic>? map) {
    final data = map ?? const <String, dynamic>{};
    return Task(
      id: id,
      title: _asString(data['title'], 'Untitled task'),
      courseCode: _asString(data['courseCode'], 'Other'),
      type: _asString(data['type'], 'Assignment'),
      priority: _asString(data['priority'], 'Medium'),
      description: _asString(data['description'], ''),
      dueDate: _asDate(data['dueDate']) ?? DateTime.now(),
      isCompleted: data['isCompleted'] is bool ? data['isCompleted'] as bool : false,
      progress: _asInt(data['progress']).clamp(0, 100).toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'courseCode': courseCode,
        'type': type,
        'priority': priority,
        'description': description,
        'dueDate': Timestamp.fromDate(dueDate),
        'isCompleted': isCompleted,
        'progress': progress,
      };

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

  static String _asString(Object? value, String fallback) =>
      value is String ? value : fallback;

  static int _asInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _asDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
