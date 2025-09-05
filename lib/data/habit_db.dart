import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:workout_helper_app_v2/data/HabitStorage.dart';
import 'package:workout_helper_app_v2/data/habit_sql_data_source.dart';
import 'package:workout_helper_app_v2/models/HAbit_Models.dart';
import 'package:workout_helper_app_v2/models/date_time.dart';

class Habitdb {
  late final HabitSqlDataSource _localDataSource;

  List<HabitModel> _habits = [];
  Map<DateTime, int> heatmapDateSet = {};

  int _completedCount = 0;
  bool _dataChanged = false;

  Habitdb() {
    _localDataSource = HabitSqlDataSource();
  }

  Future<DateTime?> getLastSyncTime() async {
    return await _localDataSource.getLastSyncTime();
  }

  // --- Data Management ---

  Future<void> updateData() async {
    try {
      await _localDataSource.saveHabits(_habits);
      await habitCalculate();
      await loadHeatmap();
      _dataChanged = false;
    } catch (e) {
      debugPrint('❌ Error updating habit data: $e');
    }
  }

  List get todaysHabitList {
    return _habits.map((habit) => habit.toLocalFormat()).toList();
  }

  set todaysHabitList(List value) {
    _habits = value.map((item) => HabitModel.fromLocalFormat(item)).toList();
    _updateCache();
  }

  Future<void> createDefaultData() async {
    try {
      debugPrint('🆕 Creating default habit data');
      _habits = HabitStorage.defaultHabits;
      await _localDataSource.setStartDate();
      await updateData();
      debugPrint('✅ Default data created successfully');
    } catch (e) {
      debugPrint('❌ Error creating default data: $e');
    }
  }

  Future<void> loadData() async {
    try {
      debugPrint('📥 Loading habit data');
      _habits = await _localDataSource.loadHabits();
      if (_habits.isNotEmpty) {
        debugPrint('📋 Loaded ${_habits.length} habits');
      } else {
        debugPrint('⚠️ No habit data found, using empty list');
      }
      _updateCache();
      await loadHeatmap();
    } catch (e) {
      debugPrint('❌ Error loading habit data: $e');
      _habits = [];
      heatmapDateSet = {};
    }
  }

  void _updateCache() {
    _completedCount = _habits.where((habit) => habit.isCompleted).length;
    _dataChanged = true;
  }

  // --- Business Logic ---

  Future<void> habitCalculate() async {
    try {
      if (!_dataChanged) {
        debugPrint('📊 Using cached completion count');
      } else {
        _completedCount = _habits.where((habit) => habit.isCompleted).length;
      }

      double completionRate =
          _habits.isEmpty ? 0.0 : _completedCount / _habits.length;
      String rateString = completionRate.toStringAsFixed(1);

      await _localDataSource.saveHabitStrength(
        todaysDateFormatted(),
        rateString,
      );
      debugPrint('📊 Habit completion rate: $rateString');
    } catch (e) {
      debugPrint('❌ Error calculating habit completion: $e');
    }
  }

  List<Map<String, dynamic>> getIncompleteHabits() {
    return _habits
        .where((habit) => !habit.isCompleted)
        .map(
          (habit) => {
            "id": habit.id,
            "name": habit.name,
            "completed": habit.isCompleted,
          },
        )
        .toList();
  }

  List<Map<String, dynamic>> getCompletedHabits() {
    return _habits
        .where((habit) => habit.isCompleted)
        .map(
          (habit) => {
            "id": habit.id,
            "name": habit.name,
            "completed": habit.isCompleted,
          },
        )
        .toList();
  }

  Future<void> loadHeatmap() async {
    try {
      String startDateStr = await _localDataSource.getStartDate();
      DateTime startDate;
      try {
        startDate = createDateTimeObject(startDateStr);
      } catch (e) {
        debugPrint('⚠️ Error parsing start date: $e');
        startDateStr = todaysDateFormatted();
        await _localDataSource.updateStartDate(startDateStr);
        startDate = DateTime.now();
      }

      int daysInBetween = DateTime.now().difference(startDate).inDays;
      // if (daysInBetween < 0 || daysInBetween > 366) {
      //   debugPrint('⚠️ Invalid days between: $daysInBetween, resetting to today');
      //   startDateStr = todaysDateFormatted();
      //   await _localDataSource.updateStartDate(startDateStr);
      //   daysInBetween = 0;
      // }

      heatmapDateSet = {};

      String lastSavedDate = await _localDataSource.getLastSavedDate();
      String todayDate = todaysDateFormatted();

      if (lastSavedDate != todayDate) {
        debugPrint('📅 New day detected, resetting habits');
        for (var habit in _habits) {
          habit.isCompleted = false;
        }
        _updateCache();
        await _localDataSource.setLastSavedDate(todayDate);
      }

      for (int i = 0; i < daysInBetween + 1; i++) {
        DateTime currentDate = startDate.add(Duration(days: i));
        String yyyymmdd = convertDateTimeToString(currentDate);

        String? habitStrength = await _localDataSource.getHabitStrength(
          yyyymmdd,
        );
        double strength = 0.0;
        try {
          strength = double.parse(habitStrength ?? "00000000");
        } catch (e) {
          debugPrint('⚠️ Error parsing strength for date $yyyymmdd: $e');
        }

        final percentForDate = <DateTime, int>{
          DateTime(currentDate.year, currentDate.month, currentDate.day):
              (strength * 10).toInt(),
        };
        heatmapDateSet.addEntries(percentForDate.entries);
      }
      debugPrint('📊 Heatmap loaded with ${heatmapDateSet.length} days');
    } catch (e) {
      debugPrint('❌ Error loading heatmap: $e');
      heatmapDateSet = {};
    }
  }

  // --- Habit CRUD ---

  HabitModel? getHabitByIndex(int index) {
    if (index >= 0 && index < _habits.length) {
      return _habits[index];
    }
    return null;
  }

  Future<void> dbAddHabit(String name) async {
    final newHabit = HabitModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    _habits.add(newHabit);
    await _localDataSource.addHabit(newHabit);
    _dataChanged = true;
    await updateData();
  }

  Future<void> dbEditHabitByIndex(int index, String newName) async {
    if (index >= 0 && index < _habits.length) {
      _habits[index].name = newName;
      await _localDataSource.updateHabit(_habits[index]);
      _dataChanged = true;
      await updateData();
    }
  }

  Future<void> dbDeleteHabitByIndex(int index) async {
    if (index >= 0 && index < _habits.length) {
      final habitToDelete = _habits[index];
      _habits.removeAt(index);
      await _localDataSource.deleteHabit(habitToDelete.id);
      _dataChanged = true;
      await updateData();
    }
  }

  Future<void> dbToggleHabitByIndex(int index, bool value) async {
    if (index >= 0 && index < _habits.length) {
      final habit = _habits[index];
      habit.isCompleted = value;
      habit.completedAt = value ? DateTime.now() : null;

      await _localDataSource.saveHabitCompletionHistory(habit.name, value);
      await _localDataSource.updateHabit(habit);

      _dataChanged = true;
      await updateData();
    }
  }
}
