import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/generated/l10n.dart';
import 'package:workout_helper_app_v2/view/widget/myalartD.dart';

void editHabit(
  int index,
  BuildContext context,
  TextEditingController habitTextController,
) {
  HabitController c = Get.put(HabitController());

  showDialog(
    context: context,
    builder: (context) {
      return Myalartd(
        hintText: S.current.EditThisHabit,
        controller: habitTextController,
        onSave: () {
          final String habitName = habitTextController.text.trim();
          if (habitName.isNotEmpty) {
            c.db.dbEditHabitByIndex(index, habitName);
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
          }
        },
      );
    },
  );
}
