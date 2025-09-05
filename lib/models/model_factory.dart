import 'package:flutter/material.dart';
import 'package:workout_helper_app_v2/models/ExerciseModel.dart';
import 'package:workout_helper_app_v2/models/HAbit_Models.dart';
import 'package:workout_helper_app_v2/models/TaskModel.dart';
import 'package:workout_helper_app_v2/models/TaskTime.dart';
import 'package:workout_helper_app_v2/models/base_model.dart';
import 'package:workout_helper_app_v2/models/theme_model.dart';

/// Factory class for creating and managing model instances
class ModelFactory {
  /// Create a model instance from a map based on the model type
  static BaseModel? createFromMap(String modelType, Map<String, dynamic> map) {
    switch (modelType.toLowerCase()) {
      case 'habit':
        return HabitModel.fromMap(map);
      case 'exercise':
        return ExerciseModel.fromMap(map);
      case 'task':
        return TaskModel.fromMap(map);
      case 'theme':
        return ThemeModel.fromMap(map);
      default:
        return null;
    }
  }

  /// Create a model instance from JSON based on the model type
  static BaseModel? createFromJson(
    String modelType,
    Map<String, dynamic> json,
  ) {
    return createFromMap(modelType, json);
  }

  /// Get the table name for a model type
  static String getTableName(String modelType) {
    switch (modelType.toLowerCase()) {
      case 'habit':
        return 'habits';
      case 'exercise':
        return 'exercises';
      case 'task':
        return 'tasks';
      case 'theme':
        return 'themes';
      default:
        throw ArgumentError('Unknown model type: $modelType');
    }
  }

  /// Get the primary key field name for a model type
  static String getPrimaryKeyField(String modelType) {
    return 'id';
  }

  /// Validate a model instance
  static bool validateModel(BaseModel model) {
    return model.validate();
  }

  /// Get validation errors for a model instance
  static List<String> getModelValidationErrors(BaseModel model) {
    return model.getValidationErrors();
  }

  /// Create a new HabitModel with default values
  static HabitModel createHabit({
    required String name,
    String? description,
    String? category,
    int priority = 3,
    String? color,
  }) {
    return HabitModel(
      name: name,
      description: description,
      category: category,
      priority: priority,
      color: color,
    );
  }

  /// Create a new ExerciseModel with default values
  static ExerciseModel createExercise({
    required String title,
    required String imageUrl,
    required int durationMinutes,
    String? description,
    String? category,
    int difficulty = 3,
    int calories = 0,
    String? instructions,
    List<String>? tags,
  }) {
    return ExerciseModel(
      title: title,
      imageUrl: imageUrl,
      time: TaskTime.fromMinutes(durationMinutes),
      description: description,
      category: category,
      difficulty: difficulty,
      calories: calories,
      instructions: instructions,
      tags: tags,
    );
  }

  /// Create a new TaskModel with default values
  static TaskModel createTask({
    required String name,
    required int durationMinutes,
  }) {
    return TaskModel(name: name, time: TaskTime.fromMinutes(durationMinutes));
  }

  /// Create a new ThemeModel with default values
  static ThemeModel createTheme({
    required String name,
    required Map<String, Color> colors,
    bool isDarkOriented = false,
  }) {
    return ThemeModel(
      name: name,
      colors: colors,
      isDarkOriented: isDarkOriented,
    );
  }

  /// Get all supported model types
  static List<String> getSupportedModelTypes() {
    return ['habit', 'exercise', 'task', 'theme'];
  }

  /// Check if a model type is supported
  static bool isModelTypeSupported(String modelType) {
    return getSupportedModelTypes().contains(modelType.toLowerCase());
  }

  /// Get model class name from model type
  static String getModelClassName(String modelType) {
    switch (modelType.toLowerCase()) {
      case 'habit':
        return 'HabitModel';
      case 'exercise':
        return 'ExerciseModel';
      case 'task':
        return 'TaskModel';
      case 'theme':
        return 'ThemeModel';
      default:
        return 'Unknown';
    }
  }

  /// Convert a list of maps to a list of model instances
  static List<BaseModel> createListFromMaps(
    String modelType,
    List<Map<String, dynamic>> maps,
  ) {
    return maps
        .map((map) => createFromMap(modelType, map))
        .where((model) => model != null)
        .cast<BaseModel>()
        .toList();
  }

  /// Convert a list of model instances to a list of maps
  static List<Map<String, dynamic>> convertListToMaps(List<BaseModel> models) {
    return models.map((model) => model.toMap()).toList();
  }

  /// Filter models by validation
  static List<BaseModel> filterValidModels(List<BaseModel> models) {
    return models.where((model) => model.validate()).toList();
  }

  /// Get all validation errors from a list of models
  static Map<String, List<String>> getAllValidationErrors(
    List<BaseModel> models,
  ) {
    final errors = <String, List<String>>{};
    for (final model in models) {
      final modelErrors = model.getValidationErrors();
      if (modelErrors.isNotEmpty) {
        errors[model.id] = modelErrors;
      }
    }
    return errors;
  }
}
