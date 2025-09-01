import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';

class HabitDetailScreen extends StatelessWidget {
  final Habit habit;
  const HabitDetailScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final habits = context.watch<HabitsProvider>();
    final data = habit.completionHistory.map((t) => t.toDate()).toList()..sort();
    final last7 = List<DateTime>.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      return DateTime(d.year, d.month, d.day);
    });
    final completedSet = data.map((d) => DateTime(d.year, d.month, d.day)).toSet();

    return Scaffold(
      appBar: AppBar(title: Text(habit.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('Category: ${habit.category} • Frequency: ${habit.frequency == Frequency.daily ? 'Daily' : 'Weekly'}'),
            const SizedBox(height: 8),
            Text('Current Streak: ${habit.currentStreak}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= last7.length) return const SizedBox();
                          final d = last7[i];
                          return Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text('${d.month}/${d.day}', style: const TextStyle(fontSize: 10)),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (i) {
                    final d = last7[i];
                    final done = completedSet.contains(d);
                    return BarChartGroupData(x: i, barRods: [BarChartRodData(toY: done ? 1 : 0)]);
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(habit.notes ?? 'No notes', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Toggle Today Complete'),
                    onPressed: () => habits.toggleComplete(habit),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                    onPressed: () async {
                      await habits.deleteHabit(habit);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
