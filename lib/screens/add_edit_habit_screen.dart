import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/habit_provider.dart';

class AddEditHabitScreen extends StatefulWidget {
  final habit;
  AddEditHabitScreen({this.habit});

  @override
  _AddEditHabitScreenState createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  Color _pickedColor = Colors.deepPurple;
  String _icon = '🔥';
  DateTime? _reminder;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.habit?.title ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit == null ? 'Add Habit' : 'Edit Habit'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                decoration: InputDecoration(labelText: 'Title'),
                validator: (v) => v == null || v.isEmpty ? 'Enter title' : null,
              ),
              SizedBox(height: 12),
              // color & icon pickers simple
              Row(
                children: [
                  Text('Color:'),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => pickColor(context),
                    child: CircleAvatar(backgroundColor: _pickedColor),
                  ),
                  SizedBox(width: 16),
                  Text('Icon:'),
                  SizedBox(width: 8),
                  GestureDetector(
                    child: Text(_icon, style: TextStyle(fontSize: 24)),
                    onTap: () => pickIcon(context),
                  ),
                ],
              ),
              Spacer(),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  if (widget.habit == null) {
                    await provider.addHabit(
                      _title.text.trim(),
                      _pickedColor.value,
                      _icon,
                      _reminder,
                    );
                  } else {
                    widget.habit.title = _title.text.trim();
                    widget.habit.colorValue = _pickedColor.value;
                    widget.habit.icon = _icon;
                    widget.habit.reminderTime = _reminder;
                    await provider.updateHabit(widget.habit);
                  }
                  Navigator.pop(context);
                },
                child: Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> pickColor(BuildContext ctx) async {
    // quick color picker dialog
    final colors = [
      Colors.deepPurple,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.blue,
    ];
    final picked = await showDialog<Color>(
      context: ctx,
      builder: (c) => SimpleDialog(
        title: Text('Pick color'),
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

  Future<void> pickIcon(BuildContext ctx) async {
    final icons = ['🔥', '🌟', '🏃', '📚', '🧘'];
    final picked = await showDialog<String>(
      context: ctx,
      builder: (c) => SimpleDialog(
        title: Text('Pick icon'),
        children: icons
            .map(
              (ic) => SimpleDialogOption(
                onPressed: () => Navigator.pop(c, ic),
                child: Text(ic, style: TextStyle(fontSize: 24)),
              ),
            )
            .toList(),
      ),
    );
    if (picked != null) setState(() => _icon = picked);
  }
}
