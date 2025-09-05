import 'package:workout_helper_app_v2/models/base_model.dart';

class HabitModel extends BaseModel {
  @override
  final String id;
  String name;
  bool isCompleted;
  @override
  final DateTime createdAt;
  @override
  DateTime? updatedAt;
  DateTime? completedAt;
  String? description;
  String? category;
  int priority; // 1-5 priority level
  bool isArchived;
  String? color; // Hex color code
  int streak; // Current streak count
  DateTime? lastCompletedDate;

  HabitModel({
    String? id,
    required this.name,
    this.isCompleted = false,
    DateTime? createdAt,
    this.updatedAt,
    this.completedAt,
    this.description,
    this.category,
    this.priority = 3,
    this.isArchived = false,
    this.color,
    this.streak = 0,
    this.lastCompletedDate,
  }) : id = id ?? BaseModel.generateId(),
       createdAt = createdAt ?? DateTime.now();

  factory HabitModel.fromMap(Map<String, dynamic> map) {
    return HabitModel(
      id: BaseModel.parseString(map['id']),
      name: BaseModel.parseString(map['name']),
      isCompleted: BaseModel.parseBool(
        map['is_completed'] ?? map['isCompleted'],
      ),
      createdAt: BaseModel.parseDateTime(map['created_at']) ?? DateTime.now(),
      updatedAt: BaseModel.parseDateTime(map['updated_at']),
      completedAt: BaseModel.parseDateTime(map['completed_at']),
      description: BaseModel.parseString(map['description']),
      category: BaseModel.parseString(map['category']),
      priority: BaseModel.parseInteger(map['priority']),
      isArchived: BaseModel.parseBool(map['is_archived']),
      color: BaseModel.parseString(map['color']),
      streak: BaseModel.parseInteger(map['streak']),
      lastCompletedDate: BaseModel.parseDateTime(map['last_completed_date']),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'description': description,
      'category': category,
      'priority': priority,
      'is_archived': isArchived ? 1 : 0,
      'color': color,
      'streak': streak,
      'last_completed_date': lastCompletedDate?.toIso8601String(),
    };
  }

  // Convert to the current format used in the app
  List<dynamic> toLocalFormat() {
    return [name, isCompleted];
  }

  // Create from the current list format used in the app
  factory HabitModel.fromLocalFormat(List<dynamic> data) {
    return HabitModel(
      id: BaseModel.generateId(),
      name: data[0],
      isCompleted: data[1],
      createdAt: DateTime.now(),
    );
  }

  // Create from JSON
  factory HabitModel.fromJson(Map<String, dynamic> json) =>
      HabitModel.fromMap(json);

  // Validation
  @override
  bool validate() {
    return name.trim().isNotEmpty &&
        priority >= 1 &&
        priority <= 5 &&
        streak >= 0;
  }

  @override
  List<String> getValidationErrors() {
    final errors = <String>[];
    if (name.trim().isEmpty) {
      errors.add('Habit name cannot be empty');
    }
    if (priority < 1 || priority > 5) {
      errors.add('Priority must be between 1 and 5');
    }
    if (streak < 0) {
      errors.add('Streak cannot be negative');
    }
    return errors;
  }

  // Business logic methods
  void markCompleted() {
    isCompleted = true;
    completedAt = DateTime.now();
    updatedAt = DateTime.now();

    // Update streak
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    if (lastCompletedDate == null) {
      // First completion
      streak = 1;
    } else if (lastCompletedDate!.day == yesterday.day &&
        lastCompletedDate!.month == yesterday.month &&
        lastCompletedDate!.year == yesterday.year) {
      // Consecutive day
      streak++;
    } else if (lastCompletedDate!.day == today.day &&
        lastCompletedDate!.month == today.month &&
        lastCompletedDate!.year == today.year) {
      // Same day, no change to streak
    } else {
      // Streak broken, reset to 1
      streak = 1;
    }

    lastCompletedDate = today;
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

  void updateCategory(String? newCategory) {
    category = newCategory;
    updatedAt = DateTime.now();
  }

  void updatePriority(int newPriority) {
    if (newPriority >= 1 && newPriority <= 5) {
      priority = newPriority;
      updatedAt = DateTime.now();
    }
  }

  void archive() {
    isArchived = true;
    updatedAt = DateTime.now();
  }

  void unarchive() {
    isArchived = false;
    updatedAt = DateTime.now();
  }

  // Getters for computed properties
  bool get isActive => !isArchived;
  bool get hasDescription => description != null && description!.isNotEmpty;
  bool get hasCategory => category != null && category!.isNotEmpty;
  String get displayName => name.trim();

  // Priority level descriptions
  String get priorityDescription {
    switch (priority) {
      case 1:
        return 'Very Low';
      case 2:
        return 'Low';
      case 3:
        return 'Medium';
      case 4:
        return 'High';
      case 5:
        return 'Very High';
      default:
        return 'Unknown';
    }
  }

  // Streak description
  String get streakDescription {
    if (streak == 0) return 'No streak yet';
    if (streak == 1) return '1 day streak';
    return '$streak day streak';
  }
}
