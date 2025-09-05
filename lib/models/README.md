# Models Documentation

This directory contains the improved model classes for the workout helper app, designed to work seamlessly with SQL databases and provide enhanced functionality.

## Overview

The models have been completely refactored to:
- Remove Hive dependencies
- Add comprehensive validation
- Support SQL database operations
- Provide better data integrity
- Include business logic methods
- Support relationships between models

## Model Architecture

### Base Model (`base_model.dart`)
- Abstract base class for all models
- Provides common functionality like ID generation, validation, and serialization
- Includes utility methods for safe data parsing
- Implements equality and toString methods

### Core Models

#### HabitModel (`HAbit_Models.dart`)
Enhanced habit tracking with:
- **New Fields**: description, category, priority, color, streak, lastCompletedDate
- **Business Logic**: markCompleted(), markIncomplete(), updateName(), archive()
- **Validation**: Name required, priority 1-5, streak non-negative
- **Computed Properties**: isActive, hasDescription, priorityDescription, streakDescription

#### ExerciseModel (`ExerciseModel.dart`)
Comprehensive exercise management with:
- **New Fields**: description, category, difficulty, calories, instructions, tags, timesCompleted
- **Business Logic**: markCompleted(), toggleFavorite(), addTag(), updateDifficulty()
- **Validation**: Title required, valid URL, difficulty 1-5, calories non-negative
- **Computed Properties**: hasDescription, difficultyDescription, durationInMinutes

#### TaskModel (`TaskModel.dart`)
Task management with:
- **New Fields**: description, isCompleted, completedAt, priority, category
- **Business Logic**: markCompleted(), markIncomplete(), updateName()
- **Validation**: Name required, valid time, priority 1-5
- **Computed Properties**: hasDescription, durationInMinutes

#### TaskTime (`TaskTime.dart`)
Enhanced time handling with:
- **New Features**: Duration conversion, arithmetic operations, validation
- **Methods**: fromDuration(), fromMinutes(), toDuration(), compareTo()
- **Operators**: +, -, *, ==, hashCode
- **Display**: formattedTime, displayTime, shortDisplayTime

#### ThemeModel (`theme_model.dart`)
Theme management with:
- **New Fields**: description, isDefault, category
- **Business Logic**: setAsDefault(), updateColor(), updateName()
- **Validation**: Required colors, valid color format
- **Computed Properties**: colorScheme, hasDescription

## Supporting Classes

### ModelFactory (`model_factory.dart`)
- Centralized model creation and management
- Type-safe model instantiation
- Validation and error handling
- List operations and filtering

### ModelValidator (`model_validator.dart`)
- Comprehensive validation system
- Custom validation rules
- Field-specific validation
- Warning generation

### ModelRelationships (`model_relationships.dart`)
- Relationship definitions between models
- Foreign key management
- Junction table support
- Relationship utilities

## Database Schema

The models support a comprehensive SQL schema with:
- **Primary Tables**: habits, exercises, tasks, themes
- **Junction Tables**: habit_exercises (many-to-many)
- **Indexes**: Performance optimization for common queries
- **Foreign Keys**: Referential integrity

## Usage Examples

### Creating Models
```dart
// Create a habit
final habit = ModelFactory.createHabit(
  name: 'Morning Exercise',
  description: '30 minutes of cardio',
  priority: 4,
  category: 'Health',
);

// Create an exercise
final exercise = ModelFactory.createExercise(
  title: 'Push-ups',
  imageUrl: 'https://example.com/pushup.jpg',
  durationMinutes: 15,
  difficulty: 3,
  calories: 100,
);
```

### Validation
```dart
// Validate a model
final result = habit.validation;
if (!result.isValid) {
  print('Errors: ${result.errorMessage}');
}

// Check specific validation
if (habit.isValid) {
  // Model is valid
}
```

### Business Logic
```dart
// Mark habit as completed
habit.markCompleted();

// Update exercise difficulty
exercise.updateDifficulty(4);

// Add tags to exercise
exercise.addTag('strength');
exercise.addTag('beginner');
```

## Migration from Hive

The models maintain backward compatibility with existing Hive data through:
- `toLocalFormat()` and `fromLocalFormat()` methods
- Automatic data migration during app initialization
- Graceful handling of missing fields

## Performance Considerations

- **Indexes**: Database indexes on frequently queried fields
- **Validation**: Efficient validation with early returns
- **Serialization**: Optimized toMap/fromMap methods
- **Memory**: Immutable design where possible

## Future Enhancements

- **Caching**: Model-level caching for frequently accessed data
- **Sync**: Real-time synchronization capabilities
- **Analytics**: Built-in analytics and reporting
- **Export**: Data export in multiple formats
