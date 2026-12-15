import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
	final FirebaseAuth _auth = FirebaseAuth.instance;
	User? get currentUser => _auth.currentUser;

	Stream<User?> authStateChanges() {
		return _auth.authStateChanges();
	}

	Future<UserCredential> signUp(
		String email,
		String password,
	) async {
		return await _auth.createUserWithEmailAndPassword(
			email: email.trim(),
			password: password,
		);
	}

	Future<UserCredential> signIn(
		String email,
		String password,
	) async {
		return await _auth.signInWithEmailAndPassword(
			email: email.trim(),
			password: password,
		);
	}

	Future<void> signOut() async {
		await _auth.signOut();
	}

	String errorMessage(String code) {
		switch (code) {
			case 'wrong-password':
			case 'user-not-found':
			case 'invalid-credential':
				return 'Incorrect email or password.';
			case 'email-already-in-use':
				return 'An account already exists with this email.';
			case 'weak-password':
				return 'Choose a stronger password.';
			case 'invalid-email':
				return 'Enter a valid email address.';
			case 'network-request-failed':
				return 'Check your internet connection and try again.';
			case 'too-many-requests':
				return 'Too many attempts. Please try again later.';
			case 'operation-not-allowed':
				return 'Email and password sign-in is not enabled.';
			default:
				return 'Authentication failed. Please try again.';
		}
	}
}