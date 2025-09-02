
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/exercise_controller.dart';
import 'package:workout_helper_app_v2/view/homepage/widget/taskCard.dart';

class ExerciseList extends StatelessWidget {
  const ExerciseList({super.key});

  @override
  Widget build(BuildContext context) {
    final ExerciseController controller = Get.put(ExerciseController());
    final exercises = controller.getAllExercises();

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        childCount: 1,
        (context, index) {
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
            child: SizedBox(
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
