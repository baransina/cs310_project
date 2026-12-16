import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/deadline_provider.dart';
import 'providers/event_provider.dart';
import 'providers/friend_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/task_provider.dart';
import 'screens/auth_gate.dart';
import 'providers/auth_provider.dart';
import 'services/event_service.dart';
import 'services/friend_service.dart';
import 'services/task_filter_service.dart';
import 'services/task_service.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppAuthProvider()),
        ChangeNotifierProvider(create: (_) => DeadlineProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            service: TaskService(),
            preferences: TaskFilterService(),
            userIdChanges:
                FirebaseAuth.instance.authStateChanges().map((u) => u?.uid),
          ),
        ),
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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CampusConnect',
        theme: ThemeData(
          fontFamily: 'Inter',
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
          ),
          scaffoldBackgroundColor: AppColors.background,
        ),
        home: const AuthGate(),
      ),
    );
  }
}