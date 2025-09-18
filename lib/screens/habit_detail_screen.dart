import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/habit.dart';
import '../provider/habit_provider.dart';
import '../widgets/progress_ring.dart';
import '../widgets/animated_streak.dart';
import 'add_edit_habit_screen.dart';
import '../utils/constants.dart';

class HabitDetailScreen extends StatelessWidget {
  final Habit habit;

  const HabitDetailScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context);
    final size = MediaQuery.of(context).size;
    final isLargeScreen = size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(habit.title),
        actions: [
          IconButton(
            tooltip: "Edit",
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddEditHabitScreen(habit: habit),
              ),
            ),
          ),
          IconButton(
            tooltip: "Delete",
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  title: const Text("Delete Habit?"),
                  content: const Text(
                    "This will remove all progress for this habit.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        "Delete",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirmed ?? false) {
                await provider.deleteHabit(habit);
                Navigator.pop(context);
              }
            },
          ),
        ],
        backgroundColor: AppColors.primaryPurple,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// Streak & Progress Ring
              Flex(
                direction: isLargeScreen ? Axis.horizontal : Axis.vertical,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ProgressRing(
                    progress: _streakProgress(),
                    size: 120,
                    color: Color(habit.colorValue),
                  ),
                  const SizedBox(height: 16, width: 16),
                  Column(
                    children: [
                      const Text(
                        "Current Streak",
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                      AnimatedStreak(number: habit.currentStreak),
                      const SizedBox(height: 12),
                      const Text(
                        "Best Streak",
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                      AnimatedStreak(number: habit.bestStreak),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 30),

              /// Monthly Calendar
              _buildCalendar(),

              const SizedBox(height: 30),

              /// Weekly Line Chart
              _buildWeeklyChart(),
            ],
          ),
        ),
      ),
      backgroundColor: const Color(0xFF0D1B2A),
    );
  }

  /// Calendar highlights completed days
  Widget _buildCalendar() {
    final completedDays = habit.history.keys.map((k) {
      final parts = k.split('-').map(int.parse).toList();
      return DateTime(parts[0], parts[1], parts[2]);
    }).toSet();

    return TableCalendar(
      firstDay: DateTime.utc(DateTime.now().year - 1, 1, 1),
      lastDay: DateTime.utc(DateTime.now().year + 1, 12, 31),
      focusedDay: DateTime.now(),
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 18),
        leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
        rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
      ),
      calendarStyle: CalendarStyle(
        todayDecoration: BoxDecoration(
          color: AppColors.accentAqua.withOpacity(0.6),
          shape: BoxShape.circle,
        ),
        selectedDecoration: BoxDecoration(
          color: AppColors.successGreen,
          shape: BoxShape.circle,
        ),
        defaultTextStyle: const TextStyle(color: Colors.white70),
        weekendTextStyle: const TextStyle(color: Colors.white60),
      ),
      calendarBuilders: CalendarBuilders(
        markerBuilder: (_, date, __) {
          if (completedDays.contains(date)) {
            return Positioned(
              bottom: 6,
              child: Icon(
                Icons.check_circle,
                size: 16,
                color: AppColors.successGreen,
              ),
            );
          }
          return null;
        },
      ),
    );
  }

  /// Weekly completion line chart
  Widget _buildWeeklyChart() {
    final now = DateTime.now();
    final weekDates = List.generate(
      7,
      (i) => now.subtract(Duration(days: 6 - i)),
    );

    final spots = weekDates.asMap().entries.map((entry) {
      final i = entry.key;
      final d = entry.value;
      final completed = habit.history['${d.year}-${d.month}-${d.day}'] ?? false;
      return FlSpot(i.toDouble(), completed ? 1 : 0);
    }).toList();

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          backgroundColor: Colors.transparent,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final date = weekDates[value.toInt()];
                  return Text(
                    [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun',
                    ][date.weekday - 1],
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 4,
              color: Color(habit.colorValue),
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Color(habit.colorValue).withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Current streak progress %
  double _streakProgress() {
    return (habit.currentStreak / 30.0).clamp(0.0, 1.0);
  }
}
