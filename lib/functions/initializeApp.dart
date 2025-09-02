import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/controller/ThemeController.Getx.dart';
import 'package:workout_helper_app_v2/controller/esp32_controller.Getx.dart';
import 'package:workout_helper_app_v2/controller/exercise_controller.dart';
import 'package:workout_helper_app_v2/controller/langController.Getx.dart';
import 'package:workout_helper_app_v2/data/HabitStorage.dart';
import 'package:workout_helper_app_v2/data/lang_storage.dart';
import 'package:workout_helper_app_v2/data/theme_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workout_helper_app_v2/models/ExerciseModel.dart';
import 'package:workout_helper_app_v2/models/TaskTime.dart';

Future<void> initializeApp() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
        Hive.registerAdapter(TaskTimeAdapter());
        Hive.registerAdapter(ExerciseModelAdapter());  
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(HabitStorage.boxName),
      Hive.openBox(ThemeStorageService.themeBox),
      Hive.openBox(LangStorage.boxName),
      // Hive.openBox(HabitStorage.boxName),
      Hive.openBox<ExerciseModel>('exercises'),

      
    ]);

    Get.put(HabitController());
    Get.put(ThemeController());
    Get.put(LangController());
    Get.put(ESP32Controller());
    Get.put(ExerciseController());
  } catch (e, stack) {
    debugPrint('Error during initialization: $e');
    debugPrint('Stack trace: $stack');
    throw Exception('Failed to initialize app: $e');
  }
}
