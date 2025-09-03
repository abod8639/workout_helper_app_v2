import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
// import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/functions/SendTask.dart';
import 'package:workout_helper_app_v2/functions/randomImageURL.dart';
import 'package:workout_helper_app_v2/models/ExerciseModel.dart';
import 'package:workout_helper_app_v2/models/TaskModel.dart';
import 'package:workout_helper_app_v2/models/TaskTime.dart';


class ExerciseController extends GetxController {
  
  final  exerciseBox = Hive.box<ExerciseModel>('exercises');
  // final c = Get.find<HabitController>();

  Future<void> addExercise({
   required String title,
   required String imageUrl,
   required TaskTime time
      } ) async {
    final exercise = ExerciseModel(
      title: title,
      imageUrl:  randomImageURL(imageUrl),
      time: time,
      // test: test
    );
    await exerciseBox.add(exercise);
        update();

  }

  List<ExerciseModel> getAllExercises() {
    return exerciseBox.values.toList();
  }

  Future<void> sendExercise(ExerciseModel exercise) async {
    await sendTask([
      TaskModel( name: exercise.title, time: exercise.time),
    ]);
  }

  Future<void> deleteExercise(ExerciseModel exercise) async {
    await exercise.delete();
    update();
  }


}

