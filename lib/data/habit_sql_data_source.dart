import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:workout_helper_app_v2/data/database_helper.dart';
import 'package:workout_helper_app_v2/models/HAbit_Models.dart';
import 'package:workout_helper_app_v2/models/date_time.dart';

class HabitSqlDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Load all habits from database
  Future<List<HabitModel>> loadHabits() async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query('habits');

      return maps.map((map) => HabitModel.fromMap(map)).toList();
    } catch (e) {
      debugPrint('❌ Error loading habits from SQL: $e');
      return [];
    }
  }

  // Save habits to database
  Future<void> saveHabits(List<HabitModel> habits) async {
    try {
      final db = await _dbHelper.database;

      // Clear existing habits
      await db.delete('habits');

      // Insert new habits
      for (final habit in habits) {
        await db.insert('habits', habit.toMap());
      }

      debugPrint('💾 Saved ${habits.length} habits to SQL database');
    } catch (e) {
      debugPrint('❌ Error saving habits to SQL: $e');
    }
  }

  // Add a single habit
  Future<void> addHabit(HabitModel habit) async {
    try {
      final db = await _dbHelper.database;
      await db.insert('habits', habit.toMap());
      debugPrint('➕ Added habit: ${habit.name}');
    } catch (e) {
      debugPrint('❌ Error adding habit to SQL: $e');
    }
  }

  // Update a habit
  Future<void> updateHabit(HabitModel habit) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'habits',
        habit.toMap(),
        where: 'id = ?',
        whereArgs: [habit.id],
      );
      debugPrint('✏️ Updated habit: ${habit.name}');
    } catch (e) {
      debugPrint('❌ Error updating habit in SQL: $e');
    }
  }

  // Delete a habit by ID
  Future<void> deleteHabit(String habitId) async {
    try {
      final db = await _dbHelper.database;
      await db.delete('habits', where: 'id = ?', whereArgs: [habitId]);
      debugPrint('🗑️ Deleted habit with ID: $habitId');
    } catch (e) {
      debugPrint('❌ Error deleting habit from SQL: $e');
    }
  }

  // Save habit completion history
  Future<void> saveHabitCompletionHistory(
    String habitName,
    bool isCompleted,
  ) async {
    try {
      final db = await _dbHelper.database;
      final today = todaysDateFormatted();

      await db.insert('habit_completion_history', {
        'habit_name': habitName,
        'date': today,
        'is_completed': isCompleted ? 1 : 0,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      debugPrint('❌ Error saving habit completion history: $e');
    }
  }

  // Get habit completion history for a specific habit
  Future<Map<DateTime, bool>> getHabitCompletionHistory(
    String habitName,
  ) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'habit_completion_history',
        where: 'habit_name = ?',
        whereArgs: [habitName],
        orderBy: 'date ASC',
      );

      final Map<DateTime, bool> history = {};
      for (final map in maps) {
        final date = DateTime.parse(map['date']);
        final isCompleted = map['is_completed'] == 1;
        history[date] = isCompleted;
      }

      return history;
    } catch (e) {
      debugPrint('❌ Error loading habit completion history: $e');
      return {};
    }
  }

  // Set start date
  Future<void> setStartDate() async {
    await _dbHelper.setSetting('start_date', todaysDateFormatted());
  }

  // Get start date
  Future<String> getStartDate() async {
    return await _dbHelper.getSettingWithDefault(
      'start_date',
      todaysDateFormatted(),
    );
  }

  // Update start date
  Future<void> updateStartDate(String date) async {
    await _dbHelper.setSetting('start_date', date);
  }

  // Save habit strength for a specific date
  Future<void> saveHabitStrength(String date, String strength) async {
    try {
      final db = await _dbHelper.database;
      await db.insert('habit_strength', {
        'date': date,
        'strength': strength,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      debugPrint('❌ Error saving habit strength: $e');
    }
  }

  // Get habit strength for a specific date
  Future<String?> getHabitStrength(String date) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> result = await db.query(
        'habit_strength',
        where: 'date = ?',
        whereArgs: [date],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return result.first['strength'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error getting habit strength: $e');
      return null;
    }
  }

  // Get last saved date
  Future<String> getLastSavedDate() async {
    return await _dbHelper.getSettingWithDefault('last_saved_date', '');
  }

  // Set last saved date
  Future<void> setLastSavedDate(String date) async {
    await _dbHelper.setSetting('last_saved_date', date);
  }

  // Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final lastSyncStr = await _dbHelper.getSetting('last_sync');
    if (lastSyncStr != null) {
      try {
        return DateTime.parse(lastSyncStr);
      } catch (e) {
        debugPrint('❌ Error parsing last sync time: $e');
      }
    }
    return null;
  }

  // Mark last sync time
  Future<void> markLastSyncTime() async {
    await _dbHelper.setSetting('last_sync', DateTime.now().toIso8601String());
  }

  // Get day count
  Future<int> getDayCount() async {
    final dayCountStr = await _dbHelper.getSetting('day_count');
    return int.tryParse(dayCountStr ?? '1') ?? 1;
  }

  // Set day count
  Future<void> setDayCount(int count) async {
    await _dbHelper.setSetting('day_count', count.toString());
  }

  // Get last reset date
  Future<DateTime?> getLastResetDate() async {
    final lastResetStr = await _dbHelper.getSetting('last_reset_date');
    if (lastResetStr != null) {
      try {
        return DateTime.parse(lastResetStr);
      } catch (e) {
        debugPrint('❌ Error parsing last reset date: $e');
      }
    }
    return null;
  }

  // Set last reset date
  Future<void> setLastResetDate(DateTime date) async {
    await _dbHelper.setSetting('last_reset_date', date.toIso8601String());
  }

  // Get all habit strengths for heatmap
  Future<Map<String, String>> getAllHabitStrengths() async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query('habit_strength');

      final Map<String, String> strengths = {};
      for (final map in maps) {
        strengths[map['date']] = map['strength'];
      }

      return strengths;
    } catch (e) {
      debugPrint('❌ Error loading all habit strengths: $e');
      return {};
    }
  }

  // Clear all data
  Future<void> clearAllData() async {
    await _dbHelper.clearAllData();
  }

  // Get setting (delegate to database helper)
  Future<String?> getSetting(String key) async {
    return await _dbHelper.getSetting(key);
  }

  // Set setting (delegate to database helper)
  Future<void> setSetting(String key, String value) async {
    await _dbHelper.setSetting(key, value);
  }
}
