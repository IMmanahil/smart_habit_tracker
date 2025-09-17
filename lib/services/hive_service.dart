import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/habit.dart';
import '../models/badge.dart';

/// HiveService handles all local storage operations using Hive.
/// This service is modular, scalable, and can support multiple boxes.
class HiveService {
  // Box names
  static const String habitBoxName = 'habitsBox';
  static const String badgeBoxName = 'badgesBox';

  /// Added alias for legacy or simplified access
  static const String habitBox = habitBoxName;

  /// Initialize Hive (call this in main() before runApp)
  static Future<void> initHive() async {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);

    await registerAdapters();
    await openBoxes();
  }

  /// Register all Hive adapters
  static Future<void> registerAdapters() async {
    // Habit Adapter
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(HabitAdapter());
    }

    // Badge Adapter
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(BadgeAdapter());
    }
  }

  /// Open all boxes needed in the app
  static Future<void> openBoxes() async {
    if (!Hive.isBoxOpen(habitBoxName)) {
      await Hive.openBox<Habit>(habitBoxName);
    }
    if (!Hive.isBoxOpen(badgeBoxName)) {
      await Hive.openBox<Badge>(badgeBoxName);
    }
  }

  /// Get habit box instance
  static Box<Habit> getHabitBox() {
    if (!Hive.isBoxOpen(habitBoxName)) {
      throw Exception(
        'Habit box is not open yet! Call HiveService.initHive() first.',
      );
    }
    return Hive.box<Habit>(habitBoxName);
  }

  /// Get badge box instance
  static Box<Badge> getBadgeBox() {
    if (!Hive.isBoxOpen(badgeBoxName)) {
      throw Exception(
        'Badge box is not open yet! Call HiveService.initHive() first.',
      );
    }
    return Hive.box<Badge>(badgeBoxName);
  }

  /// Clear all data in a box (optional)
  static Future<void> clearBox(String boxName) async {
    if (Hive.isBoxOpen(boxName)) {
      final box = Hive.box(boxName);
      await box.clear();
    }
  }
}
