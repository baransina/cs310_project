import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event_model.dart';

class EventException implements Exception {
  EventException(this.message);
  final String message;

  @override
  String toString() => message;
}

class EventService {
  EventService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  Stream<List<EventModel>> watchUpcomingEvents() {
    final from = DateTime.now().subtract(const Duration(hours: 12));
    return _events
        .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .orderBy('dateTime')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(EventModel.fromFirestore).toList());
  }

  Future<String> createEvent(EventModel event) async {
    final ref = await _events.add({
      ...event.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> joinEvent({
    required String eventId,
    required String uid,
    required String name,
  }) {
    final ref = _events.doc(eventId);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw EventException('This session was cancelled');
      }
      final event = EventModel.fromFirestore(snap);
      if (event.isJoinedBy(uid)) return;
      if (event.isFull) throw EventException('This session is full');
      tx.update(ref, {
        'attendeeIds': FieldValue.arrayUnion([uid]),
        'attendeeNames.$uid': name,
      });
    });
  }

  Future<void> leaveEvent({required String eventId, required String uid}) {
    return _events.doc(eventId).update({
      'attendeeIds': FieldValue.arrayRemove([uid]),
      'attendeeNames.$uid': FieldValue.delete(),
    });
  }

  Future<void> deleteEvent(String eventId) {
    return _events.doc(eventId).delete();
  }
}
