import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/friend.dart';

class FriendService {
  FriendService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> _following(String uid) =>
      _users.doc(uid).collection('following');

  Stream<List<Friend>> watchFollowing(String uid) {
    return _following(uid).snapshots().map((snapshot) {
      final friends = snapshot.docs.map(Friend.fromFirestore).toList();
      friends.sort((a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
      return friends;
    });
  }

  Future<void> follow(String uid, Friend friend) {
    return _following(uid).doc(friend.uid).set({
      ...friend.toMap(),
      'since': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unfollow(String uid, String friendUid) {
    return _following(uid).doc(friendUid).delete();
  }

  Future<Friend?> findByEmail(String email) async {
    final snapshot = await _users
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return Friend.fromFirestore(snapshot.docs.first);
  }

  Future<List<Friend>> findClassmates(List<String> courses) async {
    if (courses.isEmpty) return [];
    final snapshot = await _users
        .where('courses', arrayContainsAny: courses.take(30).toList())
        .limit(100)
        .get();
    return snapshot.docs.map(Friend.fromFirestore).toList();
  }
}
