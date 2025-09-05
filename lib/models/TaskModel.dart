import 'package:workout_helper_app_v2/models/base_model.dart';
import 'package:workout_helper_app_v2/models/TaskTime.dart';

class TaskModel extends BaseModel {
  @override
  final String id;
  String name;
  TaskTime time;
  @override
  final DateTime createdAt;
  @override
  DateTime? updatedAt;
  String? description;
  bool isCompleted;
  DateTime? completedAt;
  int priority; // 1-5 priority level
  String? category;

  TaskModel({
    String? id,
    required this.name,
    required this.time,
    DateTime? createdAt,
    this.updatedAt,
    this.description,
    this.isCompleted = false,
    this.completedAt,
    this.priority = 3,
    this.category,
  }) : id = id ?? BaseModel.generateId(),
       createdAt = createdAt ?? DateTime.now();

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: BaseModel.parseString(map['id']),
      name: BaseModel.parseString(map['name']),
      time: TaskTime.fromMap(map['time'] ?? {}),
      createdAt: BaseModel.parseDateTime(map['created_at']) ?? DateTime.now(),
      updatedAt: BaseModel.parseDateTime(map['updated_at']),
      description: BaseModel.parseString(map['description']),
      isCompleted: BaseModel.parseBool(map['is_completed']),
      completedAt: BaseModel.parseDateTime(map['completed_at']),
      priority: BaseModel.parseInteger(map['priority']),
      category: BaseModel.parseString(map['category']),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'time': time.toMap(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'description': description,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.toIso8601String(),
      'priority': priority,
      'category': category,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      TaskModel.fromMap(json);

  @override
  bool validate() {
    return name.trim().isNotEmpty &&
        time.isValid &&
        priority >= 1 &&
        priority <= 5;
  }

  @override
  List<String> getValidationErrors() {
    final errors = <String>[];
    if (name.trim().isEmpty) {
      errors.add('Task name cannot be empty');
    }
    if (!time.isValid) {
      errors.add('Task time is invalid');
    }
    if (priority < 1 || priority > 5) {
      errors.add('Priority must be between 1 and 5');
    }
    return errors;
  }

  // Business logic methods
  void markCompleted() {
    isCompleted = true;
    completedAt = DateTime.now();
    updatedAt = DateTime.now();
  }

  void markIncomplete() {
    isCompleted = false;
    completedAt = null;
    updatedAt = DateTime.now();
  }

  void updateName(String newName) {
    name = newName;
    updatedAt = DateTime.now();
  }

  void updateDescription(String? newDescription) {
    description = newDescription;
    updatedAt = DateTime.now();
  }

  void updatePriority(int newPriority) {
    if (newPriority >= 1 && newPriority <= 5) {
      priority = newPriority;
      updatedAt = DateTime.now();
    }
  }

  // Getters for computed properties
  bool get hasDescription => description != null && description!.isNotEmpty;
  bool get hasCategory => category != null && category!.isNotEmpty;
  String get displayName => name.trim();

  // Duration in minutes
  int get durationInMinutes => time.totalMinutes;

  // Duration description
  String get durationDescription => time.displayTime;
}
