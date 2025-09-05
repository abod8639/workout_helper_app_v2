import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:workout_helper_app_v2/data/HabitStorage.dart';
import 'package:workout_helper_app_v2/data/habit_sql_data_source.dart';
import 'package:workout_helper_app_v2/models/HAbit_Models.dart';

//  - habits: id, name, is_completed, created_at, completed_at
//  - habit_strength: date, strength (for heatmap data)
//  - habit_completion_history: habit_name, date, is_completed
//  - app_settings: key, value (for app configuration)

class HiveToSqlMigration {
  static Future<bool> migrateData() async {
    try {
      debugPrint('🔄 Starting migration from Hive to SQL...');

      // Check if migration has already been done
      final sqlDataSource = HabitSqlDataSource();
      final migrationDone = await sqlDataSource.getSetting(
        'migration_completed',
      );
      if (migrationDone == 'true') {
        debugPrint('✅ Migration already completed, skipping...');
        return true;
      }

      // Check if Hive data exists
      if (!Hive.isBoxOpen(HabitStorage.boxName)) {
        await Hive.openBox(HabitStorage.boxName);
      }

      final Box hiveBox = Hive.box(HabitStorage.boxName);

      // Check if there's any data to migrate
      final hasHiveData = hiveBox.get(HabitStorage.habitListKey) != null;
      if (!hasHiveData) {
        debugPrint('ℹ️ No Hive data found, skipping migration...');
        await sqlDataSource.setSetting('migration_completed', 'true');
        return true;
      }

      // Migrate habits
      await _migrateHabits(hiveBox, sqlDataSource);

      // Migrate app settings
      await _migrateAppSettings(hiveBox, sqlDataSource);

      // Migrate habit strength data
      await _migrateHabitStrengthData(hiveBox, sqlDataSource);

      // Migrate habit completion history
      await _migrateHabitCompletionHistory(hiveBox, sqlDataSource);

      // Mark migration as completed
      await sqlDataSource.setSetting('migration_completed', 'true');

      debugPrint('✅ Migration completed successfully!');
      return true;
    } catch (e) {
      debugPrint('❌ Error during migration: $e');
      return false;
    }
  }

  static Future<void> _migrateHabits(
    Box hiveBox,
    HabitSqlDataSource sqlDataSource,
  ) async {
    try {
      final List? hiveHabits = hiveBox.get(HabitStorage.habitListKey);
      if (hiveHabits != null) {
        final List<HabitModel> habits =
            hiveHabits.map((item) => HabitModel.fromLocalFormat(item)).toList();

        await sqlDataSource.saveHabits(habits);
        debugPrint('📋 Migrated ${habits.length} habits');
      }
    } catch (e) {
      debugPrint('❌ Error migrating habits: $e');
    }
  }

  static Future<void> _migrateAppSettings(
    Box hiveBox,
    HabitSqlDataSource sqlDataSource,
  ) async {
    try {
      // Migrate day count
      final dayCount = hiveBox.get(HabitStorage.dayCountKey);
      if (dayCount != null) {
        await sqlDataSource.setDayCount(dayCount);
      }

      // Migrate start date
      final startDate = hiveBox.get(HabitStorage.startDayKey);
      if (startDate != null) {
        await sqlDataSource.updateStartDate(startDate);
      }

      // Migrate last saved date
      final lastSavedDate = hiveBox.get(HabitStorage.lastSavedDateKey);
      if (lastSavedDate != null) {
        await sqlDataSource.setLastSavedDate(lastSavedDate);
      }

      // Migrate last reset date
      final lastResetDateStr = hiveBox.get(HabitStorage.lastResetDateKey);
      if (lastResetDateStr != null) {
        try {
          final lastResetDate = DateTime.parse(lastResetDateStr);
          await sqlDataSource.setLastResetDate(lastResetDate);
        } catch (e) {
          debugPrint('⚠️ Error parsing last reset date: $e');
        }
      }

      // Migrate last sync time
      final lastSyncStr = hiveBox.get('last_sync');
      if (lastSyncStr != null) {
        try {
          await sqlDataSource.markLastSyncTime();
        } catch (e) {
          debugPrint('⚠️ Error parsing last sync time: $e');
        }
      }

      debugPrint('⚙️ Migrated app settings');
    } catch (e) {
      debugPrint('❌ Error migrating app settings: $e');
    }
  }

  static Future<void> _migrateHabitStrengthData(
    Box hiveBox,
    HabitSqlDataSource sqlDataSource,
  ) async {
    try {
      // Get all keys that start with the habit strength prefix
      final allKeys = hiveBox.keys.toList();
      final strengthKeys =
          allKeys
              .where(
                (key) =>
                    key.toString().startsWith(HabitStorage.habitStrengthPrefix),
              )
              .toList();

      for (final key in strengthKeys) {
        final strength = hiveBox.get(key);
        if (strength != null) {
          // Extract date from key (remove prefix)
          final date = key.toString().substring(
            HabitStorage.habitStrengthPrefix.length,
          );
          await sqlDataSource.saveHabitStrength(date, strength.toString());
        }
      }

      debugPrint('💪 Migrated ${strengthKeys.length} habit strength records');
    } catch (e) {
      debugPrint('❌ Error migrating habit strength data: $e');
    }
  }

  static Future<void> _migrateHabitCompletionHistory(
    Box hiveBox,
    HabitSqlDataSource sqlDataSource,
  ) async {
    try {
      // Get all keys that contain habit completion history pattern
      final allKeys = hiveBox.keys.toList();
      final historyKeys =
          allKeys
              .where(
                (key) =>
                    key.toString().contains('_') &&
                    !key.toString().startsWith(
                      HabitStorage.habitStrengthPrefix,
                    ) &&
                    key != HabitStorage.habitListKey &&
                    key != HabitStorage.dayCountKey &&
                    key != HabitStorage.startDayKey &&
                    key != HabitStorage.lastSavedDateKey &&
                    key != HabitStorage.lastResetDateKey &&
                    key != 'last_sync',
              )
              .toList();

      for (final key in historyKeys) {
        final completed = hiveBox.get(key);
        if (completed != null) {
          // Parse habit name and date from key (format: "habitName_YYYYMMDD")
          final keyStr = key.toString();
          final lastUnderscoreIndex = keyStr.lastIndexOf('_');
          if (lastUnderscoreIndex > 0) {
            final habitName = keyStr.substring(0, lastUnderscoreIndex);
            // Note: We don't need to pass the date as saveHabitCompletionHistory uses today's date
            await sqlDataSource.saveHabitCompletionHistory(
              habitName,
              completed,
            );
          }
        }
      }

      debugPrint(
        '📊 Migrated ${historyKeys.length} habit completion history records',
      );
    } catch (e) {
      debugPrint('❌ Error migrating habit completion history: $e');
    }
  }

  static Future<void> clearHiveData() async {
    try {
      if (Hive.isBoxOpen(HabitStorage.boxName)) {
        final Box hiveBox = Hive.box(HabitStorage.boxName);
        await hiveBox.clear();
        debugPrint('🗑️ Cleared Hive data after successful migration');
      }
    } catch (e) {
      debugPrint('❌ Error clearing Hive data: $e');
    }
  }
}
