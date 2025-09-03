import 'package:workout_helper_app_v2/models/ExerciseModel.dart';

class HabitModel {
  final String id;
  String name;
  bool isCompleted;
  final DateTime createdAt;
  DateTime? completedAt;
  // final ExerciseModel? exercise;

  HabitModel({
    String? id,
    required this.name,
    required this.isCompleted,
    required this.createdAt,
    // required this.exercise,
    
    this.completedAt,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  factory HabitModel.fromMap(Map<String, dynamic> map) {
    return HabitModel(
      // exercise: map['exercise'] != null
      //     ? ExerciseModel(imageUrl: map['exercise']['imageUrl'] ?? '', title: map['exercise']['title'] ?? '', time: map['exercise']['time'] ?? '')
      //     : null,
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      createdAt:
          map['created_at'] != null
              ? DateTime.parse(map['created_at'])
              : DateTime.now(),
      completedAt:
          map['completed_at'] != null
              ? DateTime.parse(map['completed_at'])
              : null,
              
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isCompleted': isCompleted,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      // 'exercise': exercise != null
      //     ? {
      //         'imageUrl': exercise!.imageUrl,
      //         'title': exercise!.title,
      //         'time': exercise!.time,
      //       }
      //     : null,
    };
  }

  // Convert to the current format used in the app
  List<dynamic> toLocalFormat() {
    return [name, isCompleted];
  }

  // Create from the current list format used in the app
  factory HabitModel.fromLocalFormat(List<dynamic> data) {
    return HabitModel(
      // exercise: </dynamic>ExerciseModel(title: data[0], imageUrl: data[1], time: data[2]),
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: data[3],
      isCompleted: data[4],
      createdAt: DateTime.now(),
    );
  }

}
