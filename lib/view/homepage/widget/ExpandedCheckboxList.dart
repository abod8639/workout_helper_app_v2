import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/functions/deleteHabit.dart';
import 'package:workout_helper_app_v2/functions/editHabit.dart';
import 'package:workout_helper_app_v2/functions/toggleHabit.dart';
import 'package:workout_helper_app_v2/view/widget/TextTaile.dart';

class CheckboxList extends StatelessWidget {
  const CheckboxList({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitController controller = Get.put(HabitController());

    final List habits = controller.db.todaysHabitList;
    return Padding(
      padding: const EdgeInsets.only(top: 40.0),
      child: SizedBox(
        height: double.infinity,
        child: AnimatedList(
          scrollDirection: Axis.vertical,
          initialItemCount: controller.db.todaysHabitList.length,
          itemBuilder: (context, index, animation) {
            controller.index.value = index;

            if (index >= controller.db.todaysHabitList.length) {
              return const SizedBox.shrink();
            }

            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              ),
              child: MyTextTaile(
                habitName: habits[index][0],
                habitCompleted: habits[index][1],
                onTap: () => toggleHabit(!habits[index][1], index),
                onDelete: (context) => deleteHabit(index, context),
                onEdit: (context) => editHabit(index, context, controller.habitTextController),
                onChanged: (value) => toggleHabit(value, index),
              ),
            ); 
          },
        ),
      ),
    );
  }
}
