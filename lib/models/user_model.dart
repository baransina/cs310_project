class UserModel {
	final String uid;
	final String email;
	final String name;
	final String major;
	final List<String> courses;
	final String nagLevel;

	UserModel({
		required this.uid,
		required this.email,
		required this.name,
		required this.major,
		required this.courses,
		required this.nagLevel,
	});

	factory UserModel.fromJson(
		Map<String, dynamic> map, {
		required String uid,
	}) {
		final List<String> courses = [];

		if (map['courses'] != null) {
			for (final course in map['courses']) {
				if (course != null) {
					courses.add(course as String);
				}
			}
		}

		return UserModel(
			uid: uid,
			email: map['email'] as String? ?? '',
			name: map['name'] as String? ?? '',
			major: map['major'] as String? ?? '',
			courses: courses,
			nagLevel: map['nagLevel'] as String? ?? 'Normal',
		);
	}

	Map<String, dynamic> toJson() {
		return {
			'uid': uid,
			'email': email,
			'name': name,
			'major': major,
			'courses': courses,
			'nagLevel': nagLevel,
		};
	}
}