import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../provider/habit_provider.dart';
import '../screens/habit_detail_screen.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  HabitCard({required this.habit});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context, listen: false);
    final color = Color(habit.colorValue);
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(child: Text(habit.icon), backgroundColor: color),
        title: Text(habit.title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Row(
          children: [
            AnimatedSwitcher(
              duration: Duration(milliseconds: 400),
              child: Text(
                '${habit.currentStreak}🔥',
                key: ValueKey(habit.currentStreak),
              ),
            ),
            SizedBox(width: 8),
            Text('Best ${habit.bestStreak}'),
          ],
        ),
        trailing: IconButton(
          icon: Icon(
            habit.history.containsKey(_todayKey())
                ? Icons.check_box
                : Icons.check_box_outline_blank,
          ),
          onPressed: () async {
            // one tap toggle with simple vibration + ripple
            final now = DateTime.now();
            await provider.toggleComplete(habit, now);
            // small haptic feedback (optional)
          },
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HabitDetailScreen(habit: habit)),
        ),
      ),
    );
  }

  String _todayKey() {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }
}
