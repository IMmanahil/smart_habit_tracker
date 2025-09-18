import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'provider/habit_provider.dart';
import 'services/notification_service.dart';
import 'services/hive_service.dart';
import 'models/habit.dart';
import 'models/badge.dart';
import 'firebase_options.dart'; // Firebase CLI generated

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(HabitAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(BadgeAdapter());

  // Open Hive boxes
  await Hive.openBox<Habit>(HiveService.habitBox);

  // Initialize notifications
  await NotificationService.instance.init();
  await NotificationService.instance.requestPermissions();

  // Load theme preference
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HabitProvider()..loadFromStorage(),
        ),
      ],
      child: MyApp(isDarkMode: isDarkMode),
    ),
  );
}
