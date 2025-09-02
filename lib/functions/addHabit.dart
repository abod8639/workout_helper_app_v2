import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/generated/l10n.dart';
import 'package:workout_helper_app_v2/view/widget/myalartD.dart';

void addHabit(BuildContext context ,TextEditingController habitTextController) {
  final c = Get.find<HabitController>();
  // c.habitTextController.clear();
  showDialog(
    context: context,
    builder: (context) {
      return Myalartd(
        hintText: S.current.Addnewhabit,
        controller: habitTextController,
        onSave: () {
          final String habitName = habitTextController.text.trim();
          if (habitName.isNotEmpty) {
            c.db.dbAddHabit(habitName);
            c.update();
            Navigator.of(context).pop();
          } else {
            Get.snackbar(
              S.current.Error,
              S.current.Thefieldcanybeempty,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.withOpacity(0.7),
              colorText: Colors.white,
            );
            c.update();
          }
        },
      );
    },
  );
}
