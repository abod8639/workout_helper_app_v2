import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/controller/ThemeController.Getx.dart';
import 'package:workout_helper_app_v2/controller/esp32_controller.Getx.dart';
import 'package:workout_helper_app_v2/controller/exercise_controller.dart';
import 'package:workout_helper_app_v2/controller/langController.Getx.dart';
import 'package:workout_helper_app_v2/data/hive_to_sql_migration.dart';
import 'package:workout_helper_app_v2/data/lang_storage.dart';
import 'package:workout_helper_app_v2/data/theme_storage.dart';

Future<void> initializeApp() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Hive for other features (theme, language)
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(ThemeStorageService.themeBox),
      Hive.openBox(LangStorage.boxName),
    ]);

    // Migrate habit data from Hive to SQL
    debugPrint('🔄 Starting data migration...');
    final migrationSuccess = await HiveToSqlMigration.migrateData();
    if (migrationSuccess) {
      debugPrint('✅ Data migration completed successfully');
    } else {
      debugPrint('⚠️ Data migration failed, but continuing with SQL database');
    }

    // Initialize controllers
    Get.put(HabitController());
    Get.put(ThemeController());
    Get.put(LangController());
    Get.put(ESP32Controller());
    Get.put(ExerciseController());

    debugPrint('✅ App initialization completed successfully');
  } catch (e, stack) {
    debugPrint('Error during initialization: $e');
    debugPrint('Stack trace: $stack');
    throw Exception('Failed to initialize app: $e');
  }
}
