import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/habit_provider.dart';
import '../utils/constants.dart';

class AddEditHabitScreen extends StatefulWidget {
  final habit;
  const AddEditHabitScreen({this.habit, super.key});

  @override
  _AddEditHabitScreenState createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  Color _pickedColor = AppColors.primaryPurple;
  String _icon = '🔥';
  DateTime? _reminder;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.habit?.title ?? '');
    _pickedColor = widget.habit?.colorValue != null
        ? Color(widget.habit.colorValue)
        : AppColors.primaryPurple;
    _icon = widget.habit?.icon ?? '🔥';
    _reminder = widget.habit?.reminderTime;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context, listen: false);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        title: Text(widget.habit == null ? 'Add Habit' : 'Edit Habit'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: size.width,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Title Input
                TextFormField(
                  controller: _title,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Enter title' : null,
                ),
                const SizedBox(height: 24),

                /// Color & Icon Pickers
                Row(
                  children: [
                    /// Color Picker
                    Expanded(
                      child: Row(
                        children: [
                          const Text(
                            'Color:',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => pickColor(context),
                            child: CircleAvatar(
                              backgroundColor: _pickedColor,
                              radius: 22,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: _pickedColor.withOpacity(0.6),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// Icon Picker
                    Expanded(
                      child: Row(
                        children: [
                          const Text(
                            'Icon:',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => pickIcon(context),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white12,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                _icon,
                                style: const TextStyle(fontSize: 28),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                /// Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;

                      if (widget.habit == null) {
                        // Adding new habit
                        await provider.addHabit(
                          _title.text.trim(),
                          _pickedColor.value,
                          _icon,
                          _reminder,
                        );
                      } else {
                        // Updating existing habit
                        widget.habit.title = _title.text.trim();
                        widget.habit.colorValue = _pickedColor.value;
                        widget.habit.icon = _icon;
                        widget.habit.reminderTime = _reminder;
                        await provider.updateHabit(widget.habit);
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            widget.habit == null
                                ? 'Habit Added Successfully'
                                : 'Habit Updated Successfully',
                          ),
                          backgroundColor: _pickedColor,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );

                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: _pickedColor,
                      shadowColor: _pickedColor.withOpacity(0.6),
                      elevation: 8,
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Color Picker Function (Fully Functional)
  Future<void> pickColor(BuildContext ctx) async {
    final colors = [
      AppColors.primaryPurple,
      AppColors.dangerRed,
      AppColors.successGreen,
      AppColors.warningAmber,
      AppColors.accentAqua,
      Colors.pink,
      Colors.teal,
    ];

    final picked = await showDialog<Color>(
      context: ctx,
      builder: (c) => SimpleDialog(
        title: const Text('Pick color', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        children: colors
            .map(
              (col) => SimpleDialogOption(
                onPressed: () => Navigator.pop(c, col),
                child: CircleAvatar(backgroundColor: col),
              ),
            )
            .toList(),
      ),
    );

    if (picked != null) setState(() => _pickedColor = picked);
  }

  /// Icon Picker Function (Fully Functional)
  Future<void> pickIcon(BuildContext ctx) async {
    final icons = ['🔥', '🌟', '🏃', '📚', '🧘', '💪', '🎯'];

    final picked = await showDialog<String>(
      context: ctx,
      builder: (c) => SimpleDialog(
        title: const Text('Pick icon', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        children: icons
            .map(
              (ic) => SimpleDialogOption(
                onPressed: () => Navigator.pop(c, ic),
                child: Text(ic, style: const TextStyle(fontSize: 28)),
              ),
            )
            .toList(),
      ),
    );

    if (picked != null) setState(() => _icon = picked);
  }
}
