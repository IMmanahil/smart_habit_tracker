import 'package:hive/hive.dart';
part 'habit.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  int colorValue;

  @HiveField(3)
  String icon; // icon name or asset path

  @HiveField(4)
  DateTime? reminderTime;

  @HiveField(5)
  int currentStreak;

  @HiveField(6)
  int bestStreak;

  @HiveField(7)
  Map<String, bool> history; // date string -> completed

  Habit({
    required this.id,
    required this.title,
    required this.colorValue,
    required this.icon,
    this.reminderTime,
    this.currentStreak = 0,
    this.bestStreak = 0,
    Map<String, bool>? history,
  }) : history = history ?? {};
}
