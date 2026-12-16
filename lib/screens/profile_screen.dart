import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
	const ProfileScreen({
		super.key,
		required this.email,
		required this.name,
		required this.major,
		required this.courses,
		required this.nagLevel,
	});

	final String email;
	final String name;
	final String major;
	final List<String> courses;
	final String nagLevel;

	@override
	State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
	final _formKey = GlobalKey<FormState>();
	final _nameController = TextEditingController();
	final _majorController = TextEditingController();
	final _courseController = TextEditingController();
	final List<String> _editedCourses = [];
	String? _courseError;
	bool _isEditing = false;
	String _editedNagLevel = 'Normal';

	void _startEditing() {
		final user = context.read<AppAuthProvider>().user;

		_editedCourses.clear();

		if (user != null) {
			_nameController.text = user.name;
			_majorController.text = user.major;
			_editedCourses.addAll(user.courses);
			_editedNagLevel = user.nagLevel;
		} 
		else {
			_nameController.text = widget.name;
			_majorController.text = widget.major;
			_editedCourses.addAll(widget.courses);
			_editedNagLevel = widget.nagLevel;
		}

		_courseController.clear();

		setState(() {
			_courseError = null;
			_isEditing = true;
		});
	}

	void _cancelEditing() {
		setState(() {
			_isEditing = false;
		});
	}
	void _addCourse() {
		final course = _courseController.text
			.trim()
			.toUpperCase()
			.replaceAll(' ', '');

		if (course.isEmpty) {
			setState(() {
				_courseError = 'Enter a course code';
			});
			return;
		}

		if (_editedCourses.contains(course)) {
			setState(() {
				_courseError = 'This course is already added';
			});
			return;
		}

		setState(() {
			_editedCourses.add(course);
			_courseError = null;
		});

		_courseController.clear();
	}

	void _removeCourse(String course) {
		setState(() {
			_editedCourses.remove(course);
		});
	}

	Future<void> _saveProfile() async {
		final auth = context.read<AppAuthProvider>();

		if (auth.isLoading) return;
		if (!_formKey.currentState!.validate()) return;

		if (_courseController.text.trim().isNotEmpty) {
			_addCourse();

			if (_courseError != null) {
				return;
			}
		}

		final success = await auth.updateProfile(
			_nameController.text,
			_majorController.text,
			List<String>.from(_editedCourses),
			_editedNagLevel,
		);

		if (!mounted) return;

		String message;

		if (success) {
			message = 'Profile saved.';

			setState(() {
				_isEditing = false;
			});
		} else {
			message = auth.errorMessage ?? 'Could not save profile.';
		}

		ScaffoldMessenger.of(context).showSnackBar(
			SnackBar(content: Text(message)),
		);
	}

	Future<void> _signOut() async {
		final auth = context.read<AppAuthProvider>();
		final success = await auth.signOut();

		if (!mounted) return;

		if (!success) {
			ScaffoldMessenger.of(context).showSnackBar(
				SnackBar(
					content: Text(auth.errorMessage ?? 'Could not sign out.'),
				),
			);
			return;
		}

		Navigator.popUntil(context, (route) => route.isFirst);
	}

	@override
	void dispose() {
		_nameController.dispose();
		_majorController.dispose();
		_courseController.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		final auth = context.watch<AppAuthProvider>();
		final user = auth.user;
		String name = widget.name;
		String major = widget.major;
		String email = widget.email;
		String nagLevel = widget.nagLevel;
		List<String> courses = widget.courses;

		if (user != null) {
			name = user.name;
			major = user.major;
			email = user.email;
			nagLevel = user.nagLevel;
			courses = user.courses;
		}

		String saveButtonText = 'Save';

		if (auth.isLoading) {
			saveButtonText = 'Saving...';
		}
		return Scaffold(
			appBar: AppBar(
				title: const Text('Profile'),
			),
			body: SafeArea(
				child: SingleChildScrollView(
					padding: const EdgeInsets.all(24),
					child: Column(
						crossAxisAlignment: CrossAxisAlignment.stretch,
						children: [
							const CircleAvatar(
								radius: 40,
								backgroundImage: AssetImage(
									'assets/images/profile_avatar.png',
								),
							),
							const SizedBox(height: 16),
							Text(
								name,
								textAlign: TextAlign.center,
								style: const TextStyle(
									fontSize: 26,
									fontWeight: FontWeight.bold,
								),
							),
							const SizedBox(height: 8),
							Text(
								major,
								textAlign: TextAlign.center,
							),
							const SizedBox(height: 8),
							Text(
								email,
								textAlign: TextAlign.center,
							),
							const SizedBox(height: 24),
							if (_isEditing)
								Form(
									key: _formKey,
									child: Column(
										crossAxisAlignment:
											CrossAxisAlignment.stretch,
										children: [
											TextFormField(
												controller: _nameController,
												decoration: const InputDecoration(
													labelText: 'Full name',
													border: OutlineInputBorder(),
												),
												validator: (value) {
													if (value == null ||
														value.trim().isEmpty) {
														return 'Enter your full name';
													}

													return null;
												},
											),
											const SizedBox(height: 16),
											TextFormField(
												controller: _majorController,
												decoration: const InputDecoration(
													labelText: 'Major',
													border: OutlineInputBorder(),
												),
												validator: (value) {
													if (value == null ||
														value.trim().isEmpty) {
														return 'Enter your major';
													}

													return null;
												},
											),
											const SizedBox(height: 16),
										],
									),
								),
							if (!_isEditing)
								OutlinedButton(
									onPressed: auth.isLoading ? null : _startEditing,
									child: const Text('Edit profile'),
								),
							const SizedBox(height: 24),
							const Text(
								'Enrolled courses',
								style: TextStyle(
									fontSize: 18,
									fontWeight: FontWeight.bold,
								),
							),
							const SizedBox(height: 12),
							if (_isEditing) ...[
								TextField(
									controller: _courseController,
									enabled: !auth.isLoading,
									decoration: InputDecoration(
										labelText: 'Course code',
										hintText: 'CS310',
										border: const OutlineInputBorder(),
										errorText: _courseError,
									),
								),
								const SizedBox(height: 8),
								OutlinedButton(
									onPressed: auth.isLoading ? null : _addCourse,
									child: const Text('Add course'),
								),
								const SizedBox(height: 12),
								if (_editedCourses.isEmpty)
									const Text('No courses added'),
								Wrap(
									spacing: 8,
									runSpacing: 8,
									children: [
										for (final course in _editedCourses)
											Chip(
												label: Text(course),
												onDeleted: auth.isLoading
													? null
													: () => _removeCourse(course),
											),
									],
								),
							] else ...[
								if (courses.isEmpty)
									const Text('No courses added'),
								Wrap(
									spacing: 8,
									runSpacing: 8,
									children: [
										for (final course in courses)
											Chip(label: Text(course)),
									],
								),
							],
							const SizedBox(height: 24),
							const Divider(),
							const SizedBox(height: 16),
							const Text(
								'Notification level',
								style: TextStyle(
									fontSize: 18,
									fontWeight: FontWeight.bold,
								),
							),
							const SizedBox(height: 8),
							if (_isEditing)
								DropdownButton<String>(
									value: _editedNagLevel,
									isExpanded: true,
									items: const [
										DropdownMenuItem(
											value: 'Calm',
											child: Text('Calm'),
										),
										DropdownMenuItem(
											value: 'Normal',
											child: Text('Normal'),
										),
										DropdownMenuItem(
											value: 'Harassment',
											child: Text('Harassment'),
										),
									],
									onChanged: auth.isLoading ? null : (value) {
										if (value == null) return;

										setState(() {
											_editedNagLevel = value;
										});
									},
								)
							else
								Text(nagLevel),
							if (_isEditing) ...[
								const SizedBox(height: 16),
								ElevatedButton(
									onPressed: auth.isLoading ? null : _saveProfile,
									child: Text(saveButtonText),
								),
								TextButton(
									onPressed: auth.isLoading ? null : _cancelEditing,
									child: const Text('Cancel'),
								),
							],
							const SizedBox(height: 24),
							if (auth.isLoading)
								const LinearProgressIndicator(),
							OutlinedButton(
								onPressed: auth.isLoading ? null : _signOut,
								child: const Text('Log out'),
							),
						],
					),
				),
			),
		);
	}
}