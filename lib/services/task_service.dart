import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';

class TaskService {
  TaskService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _tasks(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  Stream<List<Task>> watchTasks(String uid) {
    return _tasks(uid).orderBy('dueDate').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Task.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> addTask(String uid, Task task) {
    return _tasks(uid).add({
      ...task.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask(String uid, Task task) {
    return _tasks(uid).doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String uid, String taskId) {
    return _tasks(uid).doc(taskId).delete();
  }

  Future<void> restoreTask(String uid, Task task) {
    return _tasks(uid).doc(task.id).set(task.toMap());
  }
}
