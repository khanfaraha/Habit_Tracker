import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

class HabitsProvider extends ChangeNotifier {
  final _fs = FirestoreService();
  List<Habit> _habits = [];
  String? _categoryFilter;
  String? _uid;
  bool _demoMode = false;

  List<Habit> get habits => _habits;
  List<Habit> get todaysHabits => _habits.where((h) => 
    _categoryFilter == null || h.category == _categoryFilter
  ).toList();
  String? get categoryFilter => _categoryFilter;
  bool get demoMode => _demoMode;

  void bind(AuthProvider auth) {
    final uid = auth.user?.uid;
    if (_uid == uid) return;
    
    _uid = uid;
    if (uid != null && uid.isNotEmpty) {
      _demoMode = false;
      _loadHabitsFromFirestore();
    } else {
      _demoMode = true;
      _loadDemoHabits();
    }
  }

  void _loadDemoHabits() {
    _habits = [
      Habit(
        id: 'demo1',
        title: 'Morning Exercise',
        category: 'Fitness',
        frequency: Frequency.daily,
        creationDate: DateTime.now().subtract(Duration(days: 7)),
        completionHistory: [
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 1))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 2))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 3))),
        ],
        currentStreak: 3,
        notes: '30 minutes of cardio or strength training',
      ),
      Habit(
        id: 'demo2',
        title: 'Read 30 minutes',
        category: 'Study',
        frequency: Frequency.daily,
        creationDate: DateTime.now().subtract(Duration(days: 14)),
        completionHistory: [
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 1))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 2))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 4))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 5))),
        ],
        currentStreak: 2,
        notes: 'Read a book or educational content',
      ),
      Habit(
        id: 'demo3',
        title: 'Drink 8 glasses of water',
        category: 'Health',
        frequency: Frequency.daily,
        creationDate: DateTime.now().subtract(Duration(days: 21)),
        completionHistory: [
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 1))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 2))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 3))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 4))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 5))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 6))),
        ],
        currentStreak: 6,
        notes: 'Stay hydrated throughout the day',
      ),
      Habit(
        id: 'demo4',
        title: 'Practice meditation',
        category: 'Mental Health',
        frequency: Frequency.daily,
        creationDate: DateTime.now().subtract(Duration(days: 10)),
        completionHistory: [
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 1))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 3))),
        ],
        currentStreak: 1,
        notes: '10 minutes of mindfulness meditation',
      ),
      Habit(
        id: 'demo5',
        title: 'Plan tomorrow',
        category: 'Productivity',
        frequency: Frequency.daily,
        creationDate: DateTime.now().subtract(Duration(days: 5)),
        completionHistory: [
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 1))),
          Timestamp.fromDate(DateTime.now().subtract(Duration(days: 2))),
        ],
        currentStreak: 2,
        notes: 'Review and plan tasks for tomorrow',
      ),
    ];
    notifyListeners();
  }

  void _loadHabitsFromFirestore() {
    if (_uid == null || _uid!.isEmpty) return;
    
    try {
      _fs.habitsCol(_uid!).snapshots().listen((snap) {
        try {
          _habits = snap.docs.map((doc) {
            try {
              return Habit.fromDoc(doc);
            } catch (e) {
              debugPrint('Error parsing habit document ${doc.id}: $e');
              // Return a default habit or skip this one
              return null;
            }
          }).where((habit) => habit != null).cast<Habit>().toList();
          notifyListeners();
        } catch (e) {
          debugPrint('Error processing habits snapshot: $e');
          _habits = [];
          notifyListeners();
        }
      }, onError: (e) {
        debugPrint('Error listening to habits collection: $e');
        _habits = [];
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Error loading habits from Firestore: $e');
      _habits = [];
      notifyListeners();
    }
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  Future<void> toggleComplete(Habit habit) async {
    if (_demoMode) {
      _toggleDemoHabitComplete(habit);
    } else {
      await _toggleFirestoreHabitComplete(habit);
    }
  }

  void _toggleDemoHabitComplete(Habit habit) {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index == -1) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (habit.isCompleted) {
      // Remove today's completion
      _habits[index] = habit.copyWith(
        completionHistory: habit.completionHistory
            .where((timestamp) {
              final completionDate = timestamp.toDate();
              final completionDay = DateTime(
                completionDate.year, 
                completionDate.month, 
                completionDate.day
              );
              return !completionDay.isAtSameMomentAs(today);
            })
            .toList(),
        currentStreak: _calculateCurrentStreak(habit.completionHistory
            .where((timestamp) {
              final completionDate = timestamp.toDate();
              final completionDay = DateTime(
                completionDate.year, 
                completionDate.month, 
                completionDate.day
              );
              return !completionDay.isAtSameMomentAs(today);
            })
            .toList()),
      );
    } else {
      // Add today's completion
      _habits[index] = habit.copyWith(
        completionHistory: [...habit.completionHistory, Timestamp.fromDate(now)],
        currentStreak: _calculateCurrentStreak([...habit.completionHistory, Timestamp.fromDate(now)]),
      );
    }
    
    notifyListeners();
  }

  Future<void> _toggleFirestoreHabitComplete(Habit habit) async {
    if (_uid == null || _uid!.isEmpty) return;
    
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      List<Timestamp> newHistory;
      if (habit.isCompleted) {
        // Remove today's completion
        newHistory = habit.completionHistory
            .where((timestamp) {
              final completionDate = timestamp.toDate();
              final completionDay = DateTime(
                completionDate.year, 
                completionDate.month, 
                completionDate.day
              );
              return !completionDay.isAtSameMomentAs(today);
            })
            .toList();
      } else {
        // Add today's completion
        newHistory = [...habit.completionHistory, Timestamp.fromDate(now)];
      }
      
      final newStreak = _calculateCurrentStreak(newHistory);
      
      await _fs.updateHabit(_uid!, habit.id, {
        'completionHistory': newHistory,
        'currentStreak': newStreak,
      });
    } catch (e) {
      debugPrint('Error toggling habit completion: $e');
    }
  }

  int _calculateCurrentStreak(List<Timestamp> history) {
    if (history.isEmpty) return 0;
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Sort completion dates in descending order
    final sortedDates = history
        .map((t) => t.toDate())
        .toList()
      ..sort((a, b) => b.compareTo(a));
    
    int streak = 0;
    DateTime currentDate = today;
    
    for (final completionDate in sortedDates) {
      final completionDay = DateTime(
        completionDate.year, 
        completionDate.month, 
        completionDate.day
      );
      
      if (currentDate.difference(completionDay).inDays <= 1) {
        streak++;
        currentDate = completionDay;
      } else {
        break;
      }
    }
    
    return streak;
  }

  Future<void> deleteHabit(Habit habit) async {
    if (_demoMode) {
      _habits.removeWhere((h) => h.id == habit.id);
      notifyListeners();
    } else {
      if (_uid == null || _uid!.isEmpty) return;
      
      try {
        await _fs.deleteHabit(_uid!, habit.id);
      } catch (e) {
        debugPrint('Error deleting habit: $e');
      }
    }
  }

  Future<void> addHabit(Map<String, dynamic> data) async {
    if (_demoMode) {
      final newHabit = Habit(
        id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        title: data['title'] ?? '',
        category: data['category'] ?? 'Others',
        frequency: data['frequency'] == 'weekly' ? Frequency.weekly : Frequency.daily,
        creationDate: DateTime.now(),
        completionHistory: [],
        currentStreak: 0,
        notes: data['notes'],
        startDate: data['startDate'],
      );
      
      _habits.add(newHabit);
      notifyListeners();
    } else {
      if (_uid == null || _uid!.isEmpty) return;
      
      try {
        await _fs.addHabit(_uid!, data);
      } catch (e) {
        debugPrint('Error adding habit: $e');
      }
    }
  }
}
