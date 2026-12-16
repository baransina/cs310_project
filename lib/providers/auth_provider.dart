import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AppAuthProvider extends ChangeNotifier {
	final AuthService _authService = AuthService();
	final UserService _userService = UserService();

	UserModel? _user;
	bool _isLoading = false;
	String? _errorMessage;

	UserModel? get user => _user;
	bool get isLoading => _isLoading;
	String? get errorMessage => _errorMessage;
	bool get needsProfile {
		final user = _user;

		if (user == null) {
			return true;
		}

		if (user.name.trim().isEmpty) {
			return true;
		}

		if (user.major.trim().isEmpty) {
			return true;
		}

		return false;
	}

	Stream<User?> authStateChanges() {
		return _authService.authStateChanges();
	}

	Future<bool> signIn(String email, String password) async {
		if (_isLoading) return false;

		_isLoading = true;
		_errorMessage = null;
		_user = null;
		notifyListeners();

		try {
			await _authService.signIn(email, password);
			return true;
		} on FirebaseAuthException catch (e) {
			_errorMessage = _authService.errorMessage(e.code);
			return false;
		} catch (e) {
			_errorMessage = 'Could not sign in. Please try again.';
			return false;
		} finally {
			_isLoading = false;
			notifyListeners();
		}
	}

	Future<UserModel?> fetchProfile(String uid) async {
		final profile = await _userService.getUser(uid);

		if (_authService.currentUser?.uid == uid) {
			_user = profile;
			notifyListeners();
		}

		return profile;
	}
	Future<bool> signUp(String email, String password) async {
		if (_isLoading) return false;

		_isLoading = true;
		_errorMessage = null;
		_user = null;
		notifyListeners();

		try {
			await _authService.signUp(email, password);
			return true;
		} on FirebaseAuthException catch (e) {
			_errorMessage = _authService.errorMessage(e.code);
			return false;
		} catch (e) {
			_errorMessage = 'Could not create your account.';
			return false;
		} finally {
			_isLoading = false;
			notifyListeners();
		}
	}

	Future<bool> completeProfile(
		String name,
		String major,
		List<String> courses,
		String nagLevel,
	) async {
		if (_isLoading) return false;

		final firebaseUser = _authService.currentUser;

		if (firebaseUser == null) {
			_errorMessage = 'Please sign in first.';
			notifyListeners();
			return false;
		}

		_isLoading = true;
		_errorMessage = null;
		notifyListeners();

		try {
			final profile = UserModel(
				uid: firebaseUser.uid,
				email: firebaseUser.email ?? '',
				name: name.trim(),
				major: major.trim(),
				courses: courses,
				nagLevel: nagLevel,
			);

			await _userService.createUser(profile);
			_user = profile;
			return true;
		} catch (e) {
			_errorMessage = 'Could not save your profile. Please try again.';
			return false;
		} finally {
			_isLoading = false;
			notifyListeners();
		}
	}

	Future<bool> updateProfile(String name, String major,List<String> courses,String nagLevel,) async {
		if (_isLoading) return false;

		final currentUser = _user;

		if (currentUser == null) {
			_errorMessage = 'Please sign in first.';
			notifyListeners();
			return false;
		}

		_isLoading = true;
		_errorMessage = null;
		notifyListeners();

		try {
			await _userService.updateProfile(currentUser.uid, name.trim(), major.trim(), courses, nagLevel,);

			_user = UserModel(
				uid: currentUser.uid,
				email: currentUser.email,
				name: name.trim(),
				major: major.trim(),
				courses: List<String>.from(courses),
				nagLevel: nagLevel,
			);

			return true;
		} catch (e) {
			_errorMessage = 'Could not update your profile.';
			return false;
		} finally {
			_isLoading = false;
			notifyListeners();
		}
	}

	Future<bool> signOut() async {
		if (_isLoading) return false;

		_isLoading = true;
		_errorMessage = null;
		notifyListeners();

		try {
			await _authService.signOut();
			_user = null;
			return true;
		} catch (e) {
			_errorMessage = 'Could not sign out. Please try again.';
			return false;
		} finally {
			_isLoading = false;
			notifyListeners();
		}
	}
}