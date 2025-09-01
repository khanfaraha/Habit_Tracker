import 'package:cloud_firestore/cloud_firestore.dart';

enum Frequency { daily, weekly }

class Habit {
  final String id;
  final String title;
  final String category;
  final Frequency frequency;
  final DateTime creationDate;
  final List<Timestamp> completionHistory;
  final int currentStreak;
  final String? notes;
  final DateTime? startDate;

  Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.frequency,
    required this.creationDate,
    required this.completionHistory,
    required this.currentStreak,
    this.notes,
    this.startDate,
  });

  /// Check if the habit is completed for today
  bool get isCompleted {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    return completionHistory.any((timestamp) {
      final completionDate = timestamp.toDate();
      final completionStart = DateTime(
        completionDate.year, 
        completionDate.month, 
        completionDate.day
      );
      return completionStart.isAtSameMomentAs(todayStart);
    });
  }

  /// Check if the habit is completed for a specific date
  bool isCompletedForDate(DateTime date) {
    final dateStart = DateTime(date.year, date.month, date.day);
    return completionHistory.any((timestamp) {
      final completionDate = timestamp.toDate();
      final completionStart = DateTime(
        completionDate.year, 
        completionDate.month, 
        completionDate.day
      );
      return completionStart.isAtSameMomentAs(dateStart);
    });
  }

  /// Get the total completion count
  int get totalCompletions => completionHistory.length;

  /// Get the longest streak achieved
  int get longestStreak {
    if (completionHistory.isEmpty) return 0;
    
    int maxStreak = 0;
    int currentStreak = 0;
    DateTime? lastDate;
    
    // Sort completion dates
    final sortedDates = completionHistory
        .map((t) => t.toDate())
        .toList()
      ..sort();
    
    for (final date in sortedDates) {
      if (lastDate == null) {
        currentStreak = 1;
      } else {
        final difference = date.difference(lastDate).inDays;
        if (difference == 1) {
          currentStreak++;
        } else {
          maxStreak = currentStreak > maxStreak ? currentStreak : maxStreak;
          currentStreak = 1;
        }
      }
      lastDate = date;
    }
    
    return currentStreak > maxStreak ? currentStreak : maxStreak;
  }

  factory Habit.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Habit(
      id: doc.id,
      title: d['title'] ?? '',
      category: d['category'] ?? 'Others',
      frequency: (d['frequency'] ?? 'daily') == 'weekly' ? Frequency.weekly : Frequency.daily,
      creationDate: d['creationDate'] != null ? (d['creationDate'] as Timestamp).toDate() : DateTime.now(),
      completionHistory: d['completionHistory'] != null 
          ? List<Timestamp>.from(d['completionHistory']) 
          : <Timestamp>[],
      currentStreak: d['currentStreak'] ?? 0,
      notes: d['notes'],
      startDate: d['startDate'] != null ? (d['startDate'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'category': category,
    'frequency': frequency == Frequency.weekly ? 'weekly' : 'daily',
    'creationDate': Timestamp.fromDate(creationDate),
    'completionHistory': completionHistory,
    'currentStreak': currentStreak,
    'notes': notes,
    'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
  };

  /// Create a copy of the habit with updated properties
  Habit copyWith({
    String? id,
    String? title,
    String? category,
    Frequency? frequency,
    DateTime? creationDate,
    List<Timestamp>? completionHistory,
    int? currentStreak,
    String? notes,
    DateTime? startDate,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      creationDate: creationDate ?? this.creationDate,
      completionHistory: completionHistory ?? this.completionHistory,
      currentStreak: currentStreak ?? this.currentStreak,
      notes: notes ?? this.notes,
      startDate: startDate ?? this.startDate,
    );
  }
}
