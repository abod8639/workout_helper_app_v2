
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/HabitController.Getx.dart';
import 'package:workout_helper_app_v2/view/widget/MonthlySummary.dart';

class SliverMonthlySummary extends StatelessWidget {
  const SliverMonthlySummary({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
      final HabitController controller = Get.put(HabitController());

    return SliverToBoxAdapter(
      child: Center(
        child: SingleChildScrollView(
          reverse: true,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: MonthlySummary(
              datasets: controller.db.heatmapDateSet,
            ),
          ),
        ),
      ),
    );
  }
}
