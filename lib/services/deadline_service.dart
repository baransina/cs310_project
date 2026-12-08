import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/deadline_model.dart';

class DeadlineService {
  final CollectionReference _deadlinesRef =
  FirebaseFirestore.instance.collection('deadlines');

  // Firestore'dan canlı (real-time) dinleme
  Stream<List<DeadlineModel>> streamDeadlines() {
    return _deadlinesRef
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => DeadlineModel.fromFirestore(doc))
        .toList());
  }

  // Yeni deadline ekleme (Create)
  Future<void> addDeadline({
    required String title,
    required String courseCode,
    required DateTime dueDate,
    int progress = 0,
  }) async {
    final deadline = DeadlineModel(
      id: '',
      title: title,
      courseCode: courseCode,
      dueDate: dueDate,
      progress: progress,
    );
    await _deadlinesRef.add(deadline.toMap());
  }

  // İlerleme yüzdesini güncelleme (Update)
  Future<void> updateProgress(String id, int newProgress) async {
    await _deadlinesRef.doc(id).update({
      'progress': newProgress.clamp(0, 100),
    });
  }

  // Deadline silme (Delete)
  Future<void> deleteDeadline(String id) async {
    await _deadlinesRef.doc(id).delete();
  }
}