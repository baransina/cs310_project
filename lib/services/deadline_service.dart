import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/deadline_model.dart';

class DeadlineService {
  // Her kullanıcının deadline'ları kendi altında: users/{uid}/deadlines
  CollectionReference _deadlinesRef(String uid) => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('deadlines');

  // Firestore'dan canlı (real-time) dinleme
  Stream<List<DeadlineModel>> streamDeadlines(String uid) {
    return _deadlinesRef(uid)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => DeadlineModel.fromFirestore(doc))
        .toList());
  }

  // Yeni deadline ekleme (Create)
  Future<void> addDeadline({
    required String uid,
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
    await _deadlinesRef(uid).add(deadline.toMap());
  }

  // İlerleme yüzdesini güncelleme (Update)
  Future<void> updateProgress(String uid, String id, int newProgress) async {
    await _deadlinesRef(uid).doc(id).update({
      'progress': newProgress.clamp(0, 100),
    });
  }

  // Deadline silme (Delete)
  Future<void> deleteDeadline(String uid, String id) async {
    await _deadlinesRef(uid).doc(id).delete();
  }
}