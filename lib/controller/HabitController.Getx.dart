// habit_controller.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/data/HabitStorage.dart';
import 'package:workout_helper_app_v2/data/habit_db.dart';
import 'package:workout_helper_app_v2/data/habit_sql_data_source.dart';
import 'package:workout_helper_app_v2/functions/checkAndResetHabits.dart';

class HabitController extends GetxController {
  final Habitdb db = Habitdb();
  final TextEditingController habitTextController = TextEditingController();
  late final HabitSqlDataSource _sqlDataSource;
  Timer? _resetCheckTimer;
  RxInt dayCount = 1.obs;
  RxInt streak = 1.obs;
  Rx<DateTime?> lastResetDate = Rx<DateTime?>(null);
  RxInt index = 0.obs;

  final Rx<Map<String, Map<DateTime, bool>>> habitHistoryMap =
      Rx<Map<String, Map<DateTime, bool>>>({});

  // Status indicators
  final RxBool isInitialized = false.obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAsync();
  }

  /// Initialize the controller asynchronously
  Future<void> _initializeAsync() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Initialize SQL data source
      _sqlDataSource = HabitSqlDataSource();

      // Initialize the database and load data
      await db.loadData();

      // Initialize reactive variables
      await _initializeReactiveState();

      // Check for habit reset
      _setupHabitResetChecking();

      isInitialized.value = true;
      debugPrint('✅ HabitController initialized successfully');
    } catch (e) {
      errorMessage.value = 'Failed to initialize: $e';
      debugPrint('❌ Error initializing HabitController: $e');

      // Try to recover
      await _attemptRecovery();
    } finally {
      isLoading.value = false;
    }
  }

  /// Initialize reactive state variables
  Future<void> _initializeReactiveState() async {
    // Load day count with a default value if not found
    dayCount.value = await _sqlDataSource.getDayCount();

    // Load last reset date
    lastResetDate.value = await _sqlDataSource.getLastResetDate();

    // Load habit history
    await _loadHabitHistory();
  }

  /// Set up periodic checking for habit resets
  void _setupHabitResetChecking() {
    // Check immediately on startup
    checkAndResetHabits();

    // Then check periodically
    _resetCheckTimer?.cancel(); // Cancel any existing timer
    _resetCheckTimer = Timer.periodic(
      const Duration(minutes: 15),
      (_) => checkAndResetHabits(),
    );

    debugPrint('🔄 Habit reset checking schedule established');
  }

  /// Attempt recovery from initialization errors
  Future<void> _attemptRecovery() async {
    try {
      // Attempt to initialize with default values
      dayCount.value = HabitStorage.defaultDayCount;
      lastResetDate.value = DateTime.now();
      await _sqlDataSource.setLastResetDate(lastResetDate.value!);

      // Create default data
      await db.createDefaultData();

      // Set up checking
      _setupHabitResetChecking();

      isInitialized.value = true;
      debugPrint('🔄 Recovery successful');
    } catch (e) {
      debugPrint('❌ Recovery failed: $e');
      errorMessage.value = 'Recovery failed: $e';
    }
  }

  Future<void> incrementDayCount() async {
    dayCount.value++;
    await _sqlDataSource.setDayCount(dayCount.value);
  }

  /// Load habit history from storage
  Future<void> _loadHabitHistory() async {
    try {
      final Map<String, Map<DateTime, bool>> history = {};
      final habits = db.todaysHabitList;

      for (var habit in habits) {
        final String habitName = habit[0];
        final Map<DateTime, bool> habitData = await _sqlDataSource.getHabitCompletionHistory(habitName);
        history[habitName] = habitData;
      }

      habitHistoryMap.value = history;
      debugPrint('📊 Loaded history for ${history.length} habits');
    } catch (e) {
      debugPrint('❌ Error loading habit history: $e');
      habitHistoryMap.value = {};
    }
  }

  @override
  void onClose() {
    _resetCheckTimer?.cancel();
    habitTextController.dispose();
    super.onClose();
  }

  bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1000.0;
  bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600.0 &&
      MediaQuery.of(context).size.width < 1000.0;
  bool isPhone(BuildContext context) =>
      MediaQuery.of(context).size.width < 600.0;

  Future<String> getStartDay() async {
    return await _sqlDataSource.getStartDate();
  }
}
