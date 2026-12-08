import 'package:cloud_firestore/cloud_firestore.dart';

class DeadlineModel {
  final String id;
  final String title;
  final String courseCode;
  final DateTime dueDate;
  final int progress; // 0 - 100 arası

  DeadlineModel({
    required this.id,
    required this.title,
    required this.courseCode,
    required this.dueDate,
    required this.progress,
  });

  factory DeadlineModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DeadlineModel(
      id: doc.id,
      title: data['title'] ?? '',
      courseCode: data['courseCode'] ?? '',
      dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      progress: (data['progress'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'courseCode': courseCode,
      'dueDate': Timestamp.fromDate(dueDate),
      'progress': progress,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}