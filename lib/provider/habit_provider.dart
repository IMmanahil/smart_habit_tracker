import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';
import '../models/badge.dart' as myBadge; // Alias for Badge
import '../services/hive_service.dart';
import '../services/streak_engine.dart';
import '../services/badge_service.dart';
import 'package:hive/hive.dart';

class HabitProvider extends ChangeNotifier {
  final Box<Habit> _box = HiveService.getHabitBox();
  final uuid = Uuid();
  List<Habit> _habits = [];

  /// Badge list with alias
  List<myBadge.Badge> _badges = [];

  List<Habit> get habits => _habits;
  List<myBadge.Badge> get badges => _badges;

  /// Load habits & badges from storage
  Future<void> loadFromStorage() async {
    _habits = _box.values.toList();
    _habits.sort((a, b) => b.currentStreak.compareTo(a.currentStreak));

    // Load badges for all habits
    _badges = BadgeService().allBadges(_habits);

    notifyListeners();
  }

  Future<void> addHabit(
    String title,
    int colorValue,
    String icon,
    DateTime? reminder,
  ) async {
    final h = Habit(
      id: uuid.v4(),
      title: title,
      colorValue: colorValue,
      icon: icon,
      reminderTime: reminder,
    );
    await _box.put(h.id, h);
    _habits.add(h);
    notifyListeners();
  }

  Future<void> updateHabit(Habit h) async {
    await h.save();
    notifyListeners();
  }

  Future<void> deleteHabit(Habit h) async {
    await h.delete();
    _habits.removeWhere((x) => x.id == h.id);
    notifyListeners();
  }

  /// Toggle habit completion for a given date
  Future<void> toggleComplete(Habit h, DateTime date) async {
    String key = _dateKey(date);
    bool completed = h.history[key] ?? false;
    if (completed) {
      h.history.remove(key);
    } else {
      h.history[key] = true;
    }

    // Update streaks
    final se = StreakEngine();
    final updated = se.computeStreaks(h);
    h.currentStreak = updated.currentStreak;
    h.bestStreak = updated.bestStreak;

    await h.save();

    // Check badges for this habit
    final bs = BadgeService();
    final unlocked = bs.checkAndUnlock(h);

    if (unlocked.isNotEmpty) {
      // Trigger UI confetti via provider or stream if needed
    }

    // Update all badges
    _badges = bs.allBadges(_habits);

    notifyListeners();
  }

  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}
