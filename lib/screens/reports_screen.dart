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
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Reports",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primaryPurple,
        elevation: 0,
      ),
      body: Container(
        width: size.width,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// Habit Dropdown
              if (habits.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white24.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: DropdownButton<Habit>(
                    value: _selectedHabit ?? habits.first,
                    dropdownColor: Colors.blue.shade800,
                    iconEnabledColor: Colors.white,
                    isExpanded: true,
                    underline: const SizedBox(),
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
                ),
              const SizedBox(height: 24),

              /// Weekly Line Chart
              if (_selectedHabit != null) _buildWeeklyChart(_selectedHabit!),
              const SizedBox(height: 32),

              /// Monthly Calendar
              if (_selectedHabit != null)
                _buildMonthlyCalendar(_selectedHabit!),
            ],
          ),
        ),
      ),
    );
  }

  /// Weekly Line Chart with Neon Glow
  Widget _buildWeeklyChart(Habit habit) {
    final now = DateTime.now();
    final weekDates = List.generate(
      7,
      (i) => now.subtract(Duration(days: 6 - i)),
    );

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
      height: 220,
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
                gradient: LinearGradient(
                  colors: [
                    Color(habit.colorValue).withOpacity(0.3),
                    Colors.transparent,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Monthly Calendar with Neon Check Marks
  Widget _buildMonthlyCalendar(Habit habit) {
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
        defaultTextStyle: const TextStyle(color: Colors.white70),
        weekendTextStyle: const TextStyle(color: Colors.white60),
      ),
      calendarBuilders: CalendarBuilders(
        markerBuilder: (_, date, events) {
          if (completedDays.contains(date)) {
            return Positioned(
              bottom: 6,
              child: Icon(
                Icons.check_circle,
                size: 18,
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
