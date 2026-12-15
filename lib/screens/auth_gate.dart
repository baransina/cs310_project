import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'profile_setup_screen.dart';
import 'root_screen.dart';

class AuthGate extends StatefulWidget {
	const AuthGate({super.key});

	@override
	State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
	late Stream<User?> _authStream;

	@override
	void initState() {
		super.initState();
		_authStream = context.read<AppAuthProvider>().authStateChanges();
	}

	@override
	Widget build(BuildContext context) {
		return StreamBuilder<User?>(
			stream: _authStream,
			builder: (context, snapshot) {
				if (snapshot.connectionState == ConnectionState.waiting) {
					return const Scaffold(
						body: Center(child: CircularProgressIndicator()),
					);
				}

				if (snapshot.hasError) {
					return const Scaffold(
						body: Center(
							child: Text('Could not check your session. Restart the app.'),
						),
					);
				}

				final user = snapshot.data;

				if (user == null) {
					return const LoginScreen();
				}

				return ProfileLoader(
					key: ValueKey(user.uid),
					uid: user.uid,
					email: user.email ?? '',
				);
			},
		);
	}
}

class ProfileLoader extends StatefulWidget {
	const ProfileLoader({
		super.key,
		required this.uid,
		required this.email,
	});

	final String uid;
	final String email;

	@override
	State<ProfileLoader> createState() => _ProfileLoaderState();
}

class _ProfileLoaderState extends State<ProfileLoader> {
	late Future<UserModel?> _profileFuture;

	@override
	void initState() {
		super.initState();
		_profileFuture = context
			.read<AppAuthProvider>()
			.fetchProfile(widget.uid);
	}

	void _retry() {
		setState(() {
			_profileFuture = context
				.read<AppAuthProvider>()
				.fetchProfile(widget.uid);
		});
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
		}
	}

	@override
	Widget build(BuildContext context) {
		final auth = context.watch<AppAuthProvider>();

		return FutureBuilder<UserModel?>(
			future: _profileFuture,
			builder: (context, snapshot) {
				if (snapshot.connectionState == ConnectionState.waiting) {
					return const Scaffold(
						body: Center(child: CircularProgressIndicator()),
					);
				}

				if (snapshot.hasError) {
					return Scaffold(
						body: Center(
							child: Column(
								mainAxisSize: MainAxisSize.min,
								children: [
									const Text('Could not load your profile.'),
									TextButton(
										onPressed: _retry,
										child: const Text('Retry'),
									),
									TextButton(
										onPressed: auth.isLoading ? null : _signOut,
										child: const Text('Log out'),
									),
								],
							),
						),
					);
				}

				if (auth.needsProfile) {
					return ProfileSetupScreen(email: widget.email);
				}

				final user = auth.user!;

				return RootScreen(
					email: user.email,
					name: user.name,
					major: user.major,
					courses: user.courses,
					nagLevel: user.nagLevel,
				);
			},
		);
	}
}