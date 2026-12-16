import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_model.dart';

class Friend {
  final String uid;
  final String name;
  final String email;
  final String major;
  final List<String> courses;

  const Friend({
    required this.uid,
    required this.name,
    required this.email,
    this.major = '',
    this.courses = const [],
  });

  String get displayName => name.trim().isNotEmpty ? name : email.split('@').first;

  factory Friend.fromUser(UserModel user) => Friend(
        uid: user.uid,
        name: user.name,
        email: user.email,
        major: user.major,
        courses: user.courses,
      );

  factory Friend.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Friend(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      major: data['major'] as String? ?? '',
      courses: List<String>.from(data['courses'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'major': major,
        'courses': courses,
      };
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
  return letters.isEmpty ? '?' : letters;
}
