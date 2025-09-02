import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/controller/exercise_controller.dart';
import 'package:workout_helper_app_v2/generated/l10n.dart';
import 'package:workout_helper_app_v2/models/TaskTime.dart';
import 'package:workout_helper_app_v2/view/widget/ExerciseDialog.dart';
import 'package:workout_helper_app_v2/view/widget/taskDialogRowButton.dart';

class AddExerciseDialog extends StatefulWidget {
  const AddExerciseDialog({super.key});

  @override
  State<AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<AddExerciseDialog> {
  final _titleController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _hoursController = TextEditingController();
  final _minutesController = TextEditingController();
  final _testController = TextEditingController();
  final exerciseController = Get.find<ExerciseController>();

  @override
  Widget build(BuildContext context) {
  final c = Get.find<HabitController>();
    return ExerciseDialog(
      titleController: _titleController,
      imageUrlController: _imageUrlController,
      hoursController: _hoursController,
      minutesController: _minutesController,
      testController: _testController,
      title: 'Add New Exercise',
      actions: [
        taskDialogRowButton(
          textButton: "Add",
          titleController: _titleController,
          hoursController: _hoursController,
          minutesController: _minutesController,
          testStringController: _testController,
          imageUrlController: _imageUrlController,
          onPressed: () async {
            if (_titleController.text.isNotEmpty) {
              final hours = int.tryParse(_hoursController.text) ?? 0;
              final minutes = int.tryParse(_minutesController.text) ?? 0;
              final test = _testController.text;

              await exerciseController.addExercise(
                title: _titleController.text,
                imageUrl: _imageUrlController.text,
                time: TaskTime(hour: hours, minute: minutes, test: test),
              );
              // setState(() {});
              c.db.dbAddHabit(_titleController.text);
              c.update();

              // addHabit(context,_titleController);
              Get.back();
              Get.back();
              // widget.onSave?.call();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  duration: const Duration(seconds: 2),
                  content: Center(
                    child: Text(
                      S.current.Thefieldcanybeempty,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              );
            }
            ////////////////////////////
          },
        ),
      ],
    );
  }
}
