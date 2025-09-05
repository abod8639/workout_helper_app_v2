import 'package:get/get.dart';
import 'package:workout_helper_app_v2/data/exercise_sql_data_source.dart';
import 'package:workout_helper_app_v2/functions/SendTask.dart';
import 'package:workout_helper_app_v2/functions/randomImageURL.dart';
import 'package:workout_helper_app_v2/models/ExerciseModel.dart';
import 'package:workout_helper_app_v2/models/TaskModel.dart';
import 'package:workout_helper_app_v2/models/TaskTime.dart';

class ExerciseController extends GetxController {
  final ExerciseSqlDataSource _dataSource = ExerciseSqlDataSource();
  final RxList<ExerciseModel> exercises = <ExerciseModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadExercises();
  }

  // Load all exercises from database
  Future<void> loadExercises() async {
    try {
      isLoading.value = true;
      final loadedExercises = await _dataSource.loadExercises();
      exercises.value = loadedExercises;
    } catch (e) {
      print('Error loading exercises: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Add a new exercise
  Future<void> addExercise({
    required String title,
    required String imageUrl,
    required TaskTime time,
    String? description,
    String? category,
    int difficulty = 3,
    int calories = 0,
    String? instructions,
    List<String>? tags,
  }) async {
    try {
      final exercise = ExerciseModel(
        title: title,
        imageUrl: randomImageURL(imageUrl),
        time: time,
        description: description,
        category: category,
        difficulty: difficulty,
        calories: calories,
        instructions: instructions,
        tags: tags,
      );

      await _dataSource.addExercise(exercise);
      await loadExercises(); // Reload to get the updated list
    } catch (e) {
      print('Error adding exercise: $e');
    }
  }

  // Update an existing exercise
  Future<void> updateExercise(ExerciseModel exercise) async {
    try {
      await _dataSource.updateExercise(exercise);
      await loadExercises(); // Reload to get the updated list
    } catch (e) {
      print('Error updating exercise: $e');
    }
  }

  // Get all exercises
  List<ExerciseModel> getAllExercises() {
    return exercises;
  }

  // Send exercise as task
  Future<void> sendExercise(ExerciseModel exercise) async {
    await sendTask([TaskModel(name: exercise.title, time: exercise.time)]);
  }

  // Delete an exercise
  Future<void> deleteExercise(ExerciseModel exercise) async {
    try {
      await _dataSource.deleteExercise(exercise.id);
      await loadExercises(); // Reload to get the updated list
    } catch (e) {
      print('Error deleting exercise: $e');
    }
  }

  // Get exercises by category
  Future<List<ExerciseModel>> getExercisesByCategory(String category) async {
    return await _dataSource.getExercisesByCategory(category);
  }

  // Get favorite exercises
  Future<List<ExerciseModel>> getFavoriteExercises() async {
    return await _dataSource.getFavoriteExercises();
  }

  // Search exercises
  Future<List<ExerciseModel>> searchExercises(String query) async {
    return await _dataSource.searchExercises(query);
  }

  // Get exercises by difficulty
  Future<List<ExerciseModel>> getExercisesByDifficulty(int difficulty) async {
    return await _dataSource.getExercisesByDifficulty(difficulty);
  }

  // Toggle exercise favorite status
  Future<void> toggleFavorite(ExerciseModel exercise) async {
    exercise.toggleFavorite();
    await updateExercise(exercise);
  }

  // Mark exercise as completed
  Future<void> markCompleted(ExerciseModel exercise) async {
    exercise.markCompleted();
    await updateExercise(exercise);
  }
}
