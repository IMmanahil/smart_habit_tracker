import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';

import '../provider/habit_provider.dart';
import '../models/habit.dart';
import '../utils/constants.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Habit? _selectedHabit;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context);
    final habits = provider.habits;

    return Scaffold(
      appBar: AppBar(title: const Text("Reports"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// Habit Filter Dropdown
            if (habits.isNotEmpty)
              DropdownButton<Habit>(
                value: _selectedHabit ?? habits.first,
                dropdownColor: AppColors.primaryPurple,
                iconEnabledColor: Colors.white,
                items: habits
                    .map(
                      (h) => DropdownMenuItem(
                        value: h,
                        child: Text(
                          h.title,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (h) => setState(() => _selectedHabit = h),
              ),
            const SizedBox(height: 20),

            /// Weekly Line Chart
            if (_selectedHabit != null) _buildWeeklyChart(_selectedHabit!),
            const SizedBox(height: 30),

            /// Monthly Calendar
            if (_selectedHabit != null) _buildMonthlyCalendar(_selectedHabit!),
          ],
        ),
      ),
    );
  }

  /// Weekly line chart
  Widget _buildWeeklyChart(Habit habit) {
    final now = DateTime.now();
    final weekDates = List.generate(
      7,
      (i) => now.subtract(Duration(days: 6 - i)),
    ); // last 7 days

    final spots = weekDates
        .map(
          (d) => FlSpot(
            weekDates.indexOf(d).toDouble(),
            habit.history.containsKey('${d.year}-${d.month}-${d.day}') &&
                    habit.history['${d.year}-${d.month}-${d.day}'] == true
                ? 1
                : 0,
          ),
        )
        .toList();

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

  /// Monthly Calendar
  Widget _buildMonthlyCalendar(Habit habit) {
    final completedDays = habit.history.keys.map((k) {
      final parts = k.split('-').map((e) => int.parse(e)).toList();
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
          color: Colors.white24,
          shape: BoxShape.circle,
        ),
        defaultTextStyle: const TextStyle(color: Colors.white70),
        weekendTextStyle: const TextStyle(color: Colors.white60),
        markerDecoration: const BoxDecoration(
          color: AppColors.successGreen,
          shape: BoxShape.circle,
        ),
      ),
      calendarBuilders: CalendarBuilders(
        markerBuilder: (_, date, events) {
          if (completedDays.contains(date)) {
            return const Positioned(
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
}
