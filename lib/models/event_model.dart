import 'package:cloud_firestore/cloud_firestore.dart';

enum EventVisibility { friends, course }

class EventModel {
  final String id;
  final String hostId;
  final String hostName;
  final String title;
  final String courseCode;
  final String location;
  final DateTime dateTime;
  final int durationMinutes;
  final int maxParticipants;
  final EventVisibility visibility;
  final String note;
  final List<String> attendeeIds;
  final Map<String, String> attendeeNames;

  const EventModel({
    required this.id,
    required this.hostId,
    required this.hostName,
    required this.title,
    required this.courseCode,
    required this.location,
    required this.dateTime,
    required this.durationMinutes,
    required this.maxParticipants,
    this.visibility = EventVisibility.course,
    this.note = '',
    this.attendeeIds = const [],
    this.attendeeNames = const {},
  });

  int get seatsTaken => attendeeIds.length;
  int get freeSeats => maxParticipants - seatsTaken;
  bool get isFull => seatsTaken >= maxParticipants;
  DateTime get endTime => dateTime.add(Duration(minutes: durationMinutes));
  bool get hasEnded => endTime.isBefore(DateTime.now());

  bool isJoinedBy(String? uid) => uid != null && attendeeIds.contains(uid);
  bool isHostedBy(String? uid) => uid != null && hostId == uid;

  String nameOf(String uid) => attendeeNames[uid] ?? 'Student';

  factory EventModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final names = (data['attendeeNames'] as Map?) ?? const {};
    return EventModel(
      id: doc.id,
      hostId: data['hostId'] as String? ?? '',
      hostName: data['hostName'] as String? ?? 'Student',
      title: data['title'] as String? ?? '',
      courseCode: data['courseCode'] as String? ?? '',
      location: data['location'] as String? ?? '',
      dateTime: (data['dateTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 60,
      maxParticipants: (data['maxParticipants'] as num?)?.toInt() ?? 6,
      visibility: data['visibility'] == 'friends'
          ? EventVisibility.friends
          : EventVisibility.course,
      note: data['note'] as String? ?? '',
      attendeeIds: List<String>.from(data['attendeeIds'] as List? ?? const []),
      attendeeNames: names.map((k, v) => MapEntry(k.toString(), v.toString())),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hostId': hostId,
      'hostName': hostName,
      'title': title,
      'courseCode': courseCode,
      'location': location,
      'dateTime': Timestamp.fromDate(dateTime),
      'durationMinutes': durationMinutes,
      'maxParticipants': maxParticipants,
      'visibility': visibility.name,
      'note': note,
      'attendeeIds': attendeeIds,
      'attendeeNames': attendeeNames,
    };
  }
}
