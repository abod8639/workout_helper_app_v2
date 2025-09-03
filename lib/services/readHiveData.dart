import 'package:workout_helper_app_v2/models/HAbit_Models.dart';
import 'package:hive/hive.dart';

Future<List<Map<String, dynamic>>> readHiveData() async {
  final box = await Hive.openBox<HabitModel>('my_model');
  return box.values
      .map(
        (model) => {
          'id': model.id,
          'name': model.name,
          'isCompleted': model.isCompleted,
          'createdAt': model.createdAt,
          'created_at': model.createdAt.toIso8601String(),
          'completed_at': model.completedAt?.toIso8601String(),
          // 'exercise': model.exercise != null
          //     ? {
          //         'imageUrl': model.exercise!.imageUrl,
          //         'title': model.exercise!.title,
          //         'time': model.exercise!.time,
          //       }
          //     : null,
        },
      )
      .toList();
}
