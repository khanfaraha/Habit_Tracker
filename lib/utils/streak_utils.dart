import 'package:cloud_firestore/cloud_firestore.dart';

class StreakUtils {
  static int calculateDailyStreak(List<Timestamp> completions) {
    if (completions.isEmpty) return 0;
    final dates = completions.map((t) => DateTime(t.toDate().year, t.toDate().month, t.toDate().day)).toSet();
    int streak = 0;
    DateTime day = DateTime.now();
    while (dates.contains(DateTime(day.year, day.month, day.day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int calculateWeeklyStreak(List<Timestamp> completions) {
    if (completions.isEmpty) return 0;
    int weekNumber(DateTime d) {
      final firstDay = DateTime(d.year, 1, 1);
      return ((d.difference(firstDay).inDays + firstDay.weekday) / 7).floor();
    }
    final weeks = completions.map((t) {
      final d = t.toDate();
      return (d.year.toString() + '-' + weekNumber(d).toString());
    }).toSet();
    int streak = 0;
    DateTime now = DateTime.now();
    int w = weekNumber(now);
    int y = now.year;
    String key(int y, int w) => '$y-$w';
    while (weeks.contains(key(y, w))) {
      streak++;
      w -= 1;
      if (w < 0) {
        y -= 1;
        w = 52;
      }
    }
    return streak;
  }
}
