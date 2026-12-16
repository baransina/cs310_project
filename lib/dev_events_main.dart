import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/event_provider.dart';
import 'providers/friend_provider.dart';
import 'screens/events/event_list_screen.dart';
import 'screens/friends/friends_screen.dart';
import 'services/event_service.dart';
import 'services/friend_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _signInForTesting();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => EventProvider(
            service: EventService(),
            authChanges: FirebaseAuth.instance.authStateChanges(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FriendProvider(
            service: FriendService(),
            authChanges: FirebaseAuth.instance.authStateChanges(),
          ),
        ),
      ],
      child: const DevEventsApp(),
    ),
  );
}

Future<void> _signInForTesting() async {
  final auth = FirebaseAuth.instance;
  if (auth.currentUser != null) return;
  try {
    final result = await auth.signInAnonymously();
    await result.user?.updateDisplayName('Test User');
  } on FirebaseAuthException catch (e) {
    debugPrint('Anonymous sign-in failed (${e.code}). '
        'Enable Anonymous in Firebase Console > Authentication.');
  }
}

class DevEventsApp extends StatelessWidget {
  const DevEventsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CampusConnect (events dev)',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const _DevShell(),
    );
  }
}

class _DevShell extends StatefulWidget {
  const _DevShell();

  @override
  State<_DevShell> createState() => _DevShellState();
}

class _DevShellState extends State<_DevShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: const [EventListScreen(), FriendsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Friends'),
        ],
      ),
    );
  }
}
