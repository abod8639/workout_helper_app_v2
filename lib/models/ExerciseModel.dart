import 'package:workout_helper_app_v2/models/base_model.dart';
import 'package:workout_helper_app_v2/models/TaskTime.dart';

class ExerciseModel extends BaseModel {
  @override
  final String id;
  String title;
  String imageUrl;
  TaskTime time;
  @override
  final DateTime createdAt;
  @override
  DateTime? updatedAt;
  String? description;
  String? category;
  int difficulty; // 1-5 difficulty level
  int calories; // Estimated calories burned
  String? instructions;
  List<String> tags;
  bool isFavorite;
  int timesCompleted;

  ExerciseModel({
    String? id,
    required this.title,
    required this.imageUrl,
    required this.time,
    DateTime? createdAt,
    this.updatedAt,
    this.description,
    this.category,
    this.difficulty = 3,
    this.calories = 0,
    this.instructions,
    List<String>? tags,
    this.isFavorite = false,
    this.timesCompleted = 0,
  }) : id = id ?? BaseModel.generateId(),
       createdAt = createdAt ?? DateTime.now(),
       tags = tags ?? [];

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: BaseModel.parseString(map['id']),
      title: BaseModel.parseString(map['title']),
      imageUrl: BaseModel.parseString(map['image_url']),
      time: TaskTime.fromMap(map['time'] ?? {}),
      createdAt: BaseModel.parseDateTime(map['created_at']) ?? DateTime.now(),
      updatedAt: BaseModel.parseDateTime(map['updated_at']),
      description: BaseModel.parseString(map['description']),
      category: BaseModel.parseString(map['category']),
      difficulty: BaseModel.parseInteger(map['difficulty']),
      calories: BaseModel.parseInteger(map['calories']),
      instructions: BaseModel.parseString(map['instructions']),
      tags:
          (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [],
      isFavorite: BaseModel.parseBool(map['is_favorite']),
      timesCompleted: BaseModel.parseInteger(map['times_completed']),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'time': time.toMap(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'calories': calories,
      'instructions': instructions,
      'tags': tags.join(','), // Store as comma-separated string
      'is_favorite': isFavorite ? 1 : 0,
      'times_completed': timesCompleted,
    };
  }

  factory ExerciseModel.fromJson(Map<String, dynamic> json) =>
      ExerciseModel.fromMap(json);

  @override
  bool validate() {
    return title.trim().isNotEmpty &&
        imageUrl.trim().isNotEmpty &&
        difficulty >= 1 &&
        difficulty <= 5 &&
        calories >= 0 &&
        timesCompleted >= 0;
  }

  @override
  List<String> getValidationErrors() {
    final errors = <String>[];
    if (title.trim().isEmpty) {
      errors.add('Exercise title cannot be empty');
    }
    if (imageUrl.trim().isEmpty) {
      errors.add('Image URL cannot be empty');
    }
    if (difficulty < 1 || difficulty > 5) {
      errors.add('Difficulty must be between 1 and 5');
    }
    if (calories < 0) {
      errors.add('Calories cannot be negative');
    }
    if (timesCompleted < 0) {
      errors.add('Times completed cannot be negative');
    }
    return errors;
  }

  // Business logic methods
  void markCompleted() {
    timesCompleted++;
    updatedAt = DateTime.now();
  }

  void toggleFavorite() {
    isFavorite = !isFavorite;
    updatedAt = DateTime.now();
  }

  void updateTitle(String newTitle) {
    title = newTitle;
    updatedAt = DateTime.now();
  }

  void updateDescription(String? newDescription) {
    description = newDescription;
    updatedAt = DateTime.now();
  }

  void updateCategory(String? newCategory) {
    category = newCategory;
    updatedAt = DateTime.now();
  }

  void updateDifficulty(int newDifficulty) {
    if (newDifficulty >= 1 && newDifficulty <= 5) {
      difficulty = newDifficulty;
      updatedAt = DateTime.now();
    }
  }

  void addTag(String tag) {
    if (!tags.contains(tag)) {
      tags.add(tag);
      updatedAt = DateTime.now();
    }
  }

  void removeTag(String tag) {
    tags.remove(tag);
    updatedAt = DateTime.now();
  }

  // Getters for computed properties
  bool get hasDescription => description != null && description!.isNotEmpty;
  bool get hasCategory => category != null && category!.isNotEmpty;
  bool get hasInstructions => instructions != null && instructions!.isNotEmpty;
  String get displayTitle => title.trim();

  // Difficulty level descriptions
  String get difficultyDescription {
    switch (difficulty) {
      case 1:
        return 'Very Easy';
      case 2:
        return 'Easy';
      case 3:
        return 'Medium';
      case 4:
        return 'Hard';
      case 5:
        return 'Very Hard';
      default:
        return 'Unknown';
    }
  }

  // Duration in minutes
  int get durationInMinutes => time.hour * 60 + time.minute;

  // Duration description
  String get durationDescription {
    if (time.hour > 0) {
      return '${time.hour}h ${time.minute}m';
    }
    return '${time.minute}m';
  }
}
