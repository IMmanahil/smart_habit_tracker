import '../models/habit.dart';

class StreakResult {
  int currentStreak;
  int bestStreak;
  StreakResult({required this.currentStreak, required this.bestStreak});
}

class StreakEngine {
  // compute current & best streak from habit.history
  StreakResult computeStreaks(Habit h) {
    final keys = h.history.keys.toList();
    // convert to sorted DateTimes
    List<DateTime> days = keys.map((k) {
      final parts = k.split('-').map((s) => int.parse(s)).toList();
      return DateTime(parts[0], parts[1], parts[2]);
    }).toList();
    days.sort();

    int best = h.bestStreak;
    int current = 0;
    if (days.isEmpty) return StreakResult(currentStreak: 0, bestStreak: best);

    // Compute contiguous sequences
    int temp = 1;
    for (int i = 1; i < days.length; i++) {
      final prev = days[i - 1];
      final cur = days[i];
      if (cur.difference(prev).inDays == 1) {
        temp += 1;
      } else if (cur.difference(prev).inDays == 0) {
        // same day duplicate - ignore
      } else {
        if (temp > best) best = temp;
        temp = 1;
      }
    }
    if (temp > best) best = temp;

    // compute current streak: check from today backwards
    DateTime today = DateTime.now();
    int streak = 0;
    DateTime check = DateTime(today.year, today.month, today.day);
    while (true) {
      final key = '${check.year}-${check.month}-${check.day}';
      if (h.history.containsKey(key) && h.history[key] == true) {
        streak += 1;
        check = check.subtract(Duration(days: 1));
      } else
        break;
    }

    return StreakResult(currentStreak: streak, bestStreak: best);
  }
}
