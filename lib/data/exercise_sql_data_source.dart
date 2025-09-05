import 'package:flutter/foundation.dart';
import 'package:workout_helper_app_v2/data/database_helper.dart';
import 'package:workout_helper_app_v2/models/ExerciseModel.dart';

class ExerciseSqlDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Load all exercises
  Future<List<ExerciseModel>> loadExercises() async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query('exercises');

      return maps.map((map) => ExerciseModel.fromMap(map)).toList();
    } catch (e) {
      debugPrint('❌ Error loading exercises: $e');
      return [];
    }
  }

  // Save all exercises
  Future<void> saveExercises(List<ExerciseModel> exercises) async {
    try {
      final db = await _dbHelper.database;

      // Clear existing exercises
      await db.delete('exercises');

      // Insert new exercises
      for (final exercise in exercises) {
        await db.insert('exercises', exercise.toMap());
      }

      debugPrint('💾 Saved ${exercises.length} exercises to SQL database');
    } catch (e) {
      debugPrint('❌ Error saving exercises: $e');
    }
  }

  // Add a new exercise
  Future<void> addExercise(ExerciseModel exercise) async {
    try {
      final db = await _dbHelper.database;
      await db.insert('exercises', exercise.toMap());
      debugPrint('➕ Added exercise: ${exercise.title}');
    } catch (e) {
      debugPrint('❌ Error adding exercise: $e');
    }
  }

  // Update an existing exercise
  Future<void> updateExercise(ExerciseModel exercise) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'exercises',
        exercise.toMap(),
        where: 'id = ?',
        whereArgs: [exercise.id],
      );
      debugPrint('✏️ Updated exercise: ${exercise.title}');
    } catch (e) {
      debugPrint('❌ Error updating exercise: $e');
    }
  }

  // Delete an exercise
  Future<void> deleteExercise(String exerciseId) async {
    try {
      final db = await _dbHelper.database;
      await db.delete('exercises', where: 'id = ?', whereArgs: [exerciseId]);
      debugPrint('🗑️ Deleted exercise with ID: $exerciseId');
    } catch (e) {
      debugPrint('❌ Error deleting exercise: $e');
    }
  }

  // Get exercise by ID
  Future<ExerciseModel?> getExerciseById(String id) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return ExerciseModel.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error getting exercise by ID: $e');
      return null;
    }
  }

  // Get exercises by category
  Future<List<ExerciseModel>> getExercisesByCategory(String category) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'category = ?',
        whereArgs: [category],
      );

      return maps.map((map) => ExerciseModel.fromMap(map)).toList();
    } catch (e) {
      debugPrint('❌ Error getting exercises by category: $e');
      return [];
    }
  }

  // Get favorite exercises
  Future<List<ExerciseModel>> getFavoriteExercises() async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'is_favorite = ?',
        whereArgs: [1],
      );

      return maps.map((map) => ExerciseModel.fromMap(map)).toList();
    } catch (e) {
      debugPrint('❌ Error getting favorite exercises: $e');
      return [];
    }
  }

  // Search exercises by title
  Future<List<ExerciseModel>> searchExercises(String query) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'title LIKE ?',
        whereArgs: ['%$query%'],
      );

      return maps.map((map) => ExerciseModel.fromMap(map)).toList();
    } catch (e) {
      debugPrint('❌ Error searching exercises: $e');
      return [];
    }
  }

  // Get exercises by difficulty
  Future<List<ExerciseModel>> getExercisesByDifficulty(int difficulty) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'difficulty = ?',
        whereArgs: [difficulty],
      );

      return maps.map((map) => ExerciseModel.fromMap(map)).toList();
    } catch (e) {
      debugPrint('❌ Error getting exercises by difficulty: $e');
      return [];
    }
  }

  // Clear all exercises
  Future<void> clearAllExercises() async {
    try {
      final db = await _dbHelper.database;
      await db.delete('exercises');
      debugPrint('🗑️ Cleared all exercises');
    } catch (e) {
      debugPrint('❌ Error clearing exercises: $e');
    }
  }
}
