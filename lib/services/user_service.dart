import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UserService {
	final FirebaseFirestore _firestore = FirebaseFirestore.instance;

	Future<void> createUser(UserModel user) async {
		await _firestore
			.collection('users')
			.doc(user.uid)
			.set(user.toJson());
	}

	Future<UserModel?> getUser(String uid) async {
		final document = await _firestore
			.collection('users')
			.doc(uid)
			.get();

		final data = document.data();

		if (data == null) {
			return null;
		}

		return UserModel.fromJson(
			data,
			uid: document.id,
		);
	}
	Future<void> updateProfile(
		String uid,
		String name,
		String major,
		List<String> courses,
		String nagLevel,
	) async {
		await _firestore.collection('users').doc(uid).update({
			'name': name,
			'major': major,
			'courses': courses,
			'nagLevel': nagLevel,
		});
	}
}