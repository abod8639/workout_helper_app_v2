import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/controller/exercise_controller.dart';
import 'package:workout_helper_app_v2/functions/deleteHabit.dart';
import 'package:workout_helper_app_v2/functions/editHabit.dart';
import 'package:workout_helper_app_v2/functions/toggleHabit.dart';
import 'package:workout_helper_app_v2/view/homepage/widget/Nohabitsyet.dart';
import 'package:workout_helper_app_v2/view/homepage/widget/taskCard.dart';
import 'package:workout_helper_app_v2/view/widget/TextTaile.dart';

class HabitList extends StatelessWidget {
  const HabitList({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitController controller = Get.put(HabitController());

    final List habits = controller.db.todaysHabitList;

    if (habits.isEmpty) {
      return SliverFillRemaining(hasScrollBody: false, child: Nohabitsyet());
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(childCount: habits.length, (
        context,
        index,
      ) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 300 + (index * 50)),
          curve: Curves.easeOutQuint,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: Opacity(opacity: value, child: child),
            );
          },
          child: MyTextTaile(
            habitName: habits[index][0],
            habitCompleted: habits[index][1],
            onTap: () => toggleHabit(!habits[index][1], index),
            onDelete: (context) => deleteHabit(index, context),
            onEdit: (context) => editHabit(index, context),
            onChanged: (value) => toggleHabit(value, index),
          ),
        );
      }),
    );
  }
}
class ExerciseList extends StatelessWidget {
  const ExerciseList({super.key});

  @override
  Widget build(BuildContext context) {
    final ExerciseController controller = Get.put(ExerciseController());
    final exercises = controller.getAllExercises();

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        childCount: controller.exerciseBox.length, (
        context,
        index,
      ) {
        return
         TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 300 + (index * 50)),
          curve: Curves.easeOutQuint,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: Opacity(opacity: value, child: child),
            );
          },
                     child:   SizedBox(
                      height: 200,
                       child: ListView(
                                       padding: const EdgeInsets.symmetric(horizontal: 16),
                                       scrollDirection: Axis.horizontal,
                                       children: [
                        ...exercises.map(
                                           (exercise) => TaskCard(
                        title: exercise.title,
                        imageUrl: exercise.imageUrl,
                        exercise: exercise, // Pass the exercise object
                        onTap: () => controller.sendExercise(exercise),
                                           ),
                                         ),
                                       ]),
                     ),

        );
      }),
    );
  }
}
