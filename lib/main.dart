import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'provider/habit_provider.dart';
import 'services/notification_service.dart';
import 'services/hive_service.dart';
import 'models/habit.dart';
import 'models/badge.dart';
import 'firebase_options.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Hive
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(HabitAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(BadgeAdapter());
  await Hive.openBox<Habit>(HiveService.habitBox);

  // Initialize notifications
  await NotificationService.instance.init();
  await NotificationService.instance.requestPermissions();

  // Load theme & onboarding preference
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;
  final seenOnboarding = prefs.getBool('seenOnboarding') ?? false;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HabitProvider()..loadFromStorage(),
        ),
      ],
      child: MyApp(isDarkMode: isDarkMode, seenOnboarding: seenOnboarding),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isDarkMode;
  final bool seenOnboarding;

  const MyApp({
    required this.isDarkMode,
    required this.seenOnboarding,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkMode ? ThemeData.dark() : ThemeData.light(),
      title: 'Smart Habit Tracker',
      initialRoute: '/', // Start with Splash
      routes: {
        '/': (_) => SplashScreen(seenOnboarding: seenOnboarding),
        '/onboarding': (_) => const OnboardingScreen(),
        '/login': (_) => const LoginScreen(),
        // '/signup': (_) => SignUpScreen(),
        '/home': (_) => const HomeScreen(),
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  final bool seenOnboarding;
  const SplashScreen({required this.seenOnboarding, super.key});

  @override
  Widget build(BuildContext context) {
    // Check auth state and navigate accordingly
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        Future.microtask(() {
          if (!seenOnboarding) {
            Navigator.pushReplacementNamed(context, '/onboarding');
          } else if (snapshot.hasData) {
            Navigator.pushReplacementNamed(context, '/home');
          } else {
            Navigator.pushReplacementNamed(context, '/login');
          }
        });

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
