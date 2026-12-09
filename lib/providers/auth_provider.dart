import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
	final AuthService _authService = AuthService();
	final UserService _userService = UserService();

	UserModel? _user;
	bool _isLoading = false;
	String? _errorMessage;

	UserModel? get user => _user;
	bool get isLoading => _isLoading;
	String? get errorMessage => _errorMessage;

	Stream<User?> authStateChanges() {
		return _authService.authStateChanges();
	}

	Future<bool> signIn(String email, String password) async {
		_isLoading = true;
		_errorMessage = null;
		_user = null;
		notifyListeners();

		try {
			final result = await _authService.signIn(
				email,
				password,
			);

			final firebaseUser = result.user;

			if (firebaseUser == null) {
				_errorMessage = 'Could not sign in.';
				return false;
			}

			_user = await _userService.getUser(firebaseUser.uid);

			if (_user == null) {
				_errorMessage =
					'You are signed in, but your profile is not set up yet.';
				return false;
			}

			return true;
		} on FirebaseAuthException catch (e) {
			_errorMessage = _authService.errorMessage(e.code);
			return false;
		} catch (e) {
			_errorMessage =
				'Could not load your profile. Please try again.';
			return false;
		} finally {
			_isLoading = false;
			notifyListeners();
		}
	}

	Future<bool> loadUser(String uid) async {
		_isLoading = true;
		_errorMessage = null;
		_user = null;
		notifyListeners();

		try {
			_user = await _userService.getUser(uid);

			if (_user == null) {
				_errorMessage = 'Your profile is not set up yet.';
				return false;
			}

			return true;
		} catch (e) {
			_errorMessage =
				'Could not load your profile. Please try again.';
			return false;
		} finally {
			_isLoading = false;
			notifyListeners();
		}
	}
}