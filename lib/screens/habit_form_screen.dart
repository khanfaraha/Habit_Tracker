import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';

class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key});

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _category = 'Health';
  Frequency _frequency = Frequency.daily;
  DateTime? _startDate;

  @override
  Widget build(BuildContext context) {
    final habits = context.watch<HabitsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('New Habit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title *', hintText: 'e.g., Drink 8 glasses of water'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Title required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _category,
                    items: const [
                      DropdownMenuItem(value: 'Health', child: Text('Health')),
                      DropdownMenuItem(value: 'Study', child: Text('Study')),
                      DropdownMenuItem(value: 'Fitness', child: Text('Fitness')),
                      DropdownMenuItem(value: 'Productivity', child: Text('Productivity')),
                      DropdownMenuItem(value: 'Mental Health', child: Text('Mental Health')),
                      DropdownMenuItem(value: 'Others', child: Text('Others')),
                    ],
                    onChanged: (v) => setState(() => _category = v ?? 'Health'),
                    decoration: const InputDecoration(labelText: 'Category *'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Frequency>(
                    value: _frequency,
                    items: const [
                      DropdownMenuItem(value: Frequency.daily, child: Text('Daily')),
                      DropdownMenuItem(value: Frequency.weekly, child: Text('Weekly')),
                    ],
                    onChanged: (v) => setState(() => _frequency = v ?? Frequency.daily),
                    decoration: const InputDecoration(labelText: 'Frequency *'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(labelText: 'Notes'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: Text(_startDate == null ? 'Start Date: Not set' : 'Start Date: ${_startDate!.toLocal().toString().split(' ').first}')),
                      TextButton(
                        onPressed: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            firstDate: DateTime(now.year-5),
                            lastDate: DateTime(now.year+5),
                            initialDate: now,
                          );
                          if (picked != null) setState(() => _startDate = picked);
                        },
                        child: const Text('Pick Date'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Create Habit'),
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        await habits.addHabit({
                          'title': _titleCtrl.text.trim(),
                          'category': _category,
                          'frequency': _frequency == Frequency.daily ? 'daily' : 'weekly',
                          'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
                          'startDate': _startDate,
                        });
                        if (mounted) Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
