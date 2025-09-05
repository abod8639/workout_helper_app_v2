import 'package:workout_helper_app_v2/models/ExerciseModel.dart';
import 'package:workout_helper_app_v2/models/HAbit_Models.dart';
import 'package:workout_helper_app_v2/models/TaskModel.dart';
import 'package:workout_helper_app_v2/models/base_model.dart';

/// Validation result containing validation status and errors
class ValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;

  const ValidationResult({
    required this.isValid,
    this.errors = const [],
    this.warnings = const [],
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;

  String get errorMessage => errors.join('; ');
  String get warningMessage => warnings.join('; ');

  @override
  String toString() {
    if (isValid) {
      return 'ValidationResult(valid)';
    }
    return 'ValidationResult(invalid: $errorMessage)';
  }
}

/// Validation rule for model fields
abstract class ValidationRule {
  String get fieldName;
  String? validate(dynamic value, BaseModel model);
}

/// Required field validation rule
class RequiredRule extends ValidationRule {
  @override
  final String fieldName;

  RequiredRule(this.fieldName);

  @override
  String? validate(dynamic value, BaseModel model) {
    if (value == null || value.toString().trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}

/// String length validation rule
class StringLengthRule extends ValidationRule {
  @override
  final String fieldName;
  final int minLength;
  final int? maxLength;

  StringLengthRule(this.fieldName, this.minLength, [this.maxLength]);

  @override
  String? validate(dynamic value, BaseModel model) {
    if (value == null) return null;

    final str = value.toString();
    if (str.length < minLength) {
      return '$fieldName must be at least $minLength characters long';
    }
    if (maxLength != null && str.length > maxLength!) {
      return '$fieldName must be no more than $maxLength characters long';
    }
    return null;
  }
}

/// Numeric range validation rule
class NumericRangeRule extends ValidationRule {
  @override
  final String fieldName;
  final num minValue;
  final num? maxValue;

  NumericRangeRule(this.fieldName, this.minValue, [this.maxValue]);

  @override
  String? validate(dynamic value, BaseModel model) {
    if (value == null) return null;

    final numValue = num.tryParse(value.toString());
    if (numValue == null) {
      return '$fieldName must be a valid number';
    }

    if (numValue < minValue) {
      return '$fieldName must be at least $minValue';
    }
    if (maxValue != null && numValue > maxValue!) {
      return '$fieldName must be no more than $maxValue';
    }
    return null;
  }
}

/// Email validation rule
class EmailRule extends ValidationRule {
  @override
  final String fieldName;

  EmailRule(this.fieldName);

  @override
  String? validate(dynamic value, BaseModel model) {
    if (value == null) return null;

    final email = value.toString().trim();
    if (email.isEmpty) return null;

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email)) {
      return '$fieldName must be a valid email address';
    }
    return null;
  }
}

/// URL validation rule
class UrlRule extends ValidationRule {
  @override
  final String fieldName;

  UrlRule(this.fieldName);

  @override
  String? validate(dynamic value, BaseModel model) {
    if (value == null) return null;

    final url = value.toString().trim();
    if (url.isEmpty) return null;

    try {
      Uri.parse(url);
      return null;
    } catch (e) {
      return '$fieldName must be a valid URL';
    }
  }
}

/// Custom validation rule
class CustomRule extends ValidationRule {
  @override
  final String fieldName;
  final String? Function(dynamic value, BaseModel model)? validator;

  CustomRule(this.fieldName, this.validator);

  @override
  String? validate(dynamic value, BaseModel model) {
    return validator?.call(value, model);
  }
}

/// Model validator that applies validation rules to models
class ModelValidator {
  static final Map<String, List<ValidationRule>> _rules = {
    'HabitModel': [
      RequiredRule('name'),
      StringLengthRule('name', 1, 100),
      NumericRangeRule('priority', 1, 5),
      NumericRangeRule('streak', 0),
      StringLengthRule('description', 0, 500),
      StringLengthRule('category', 0, 50),
      CustomRule('color', _validateColor),
    ],
    'ExerciseModel': [
      RequiredRule('title'),
      StringLengthRule('title', 1, 100),
      RequiredRule('imageUrl'),
      UrlRule('imageUrl'),
      NumericRangeRule('difficulty', 1, 5),
      NumericRangeRule('calories', 0),
      NumericRangeRule('timesCompleted', 0),
      StringLengthRule('description', 0, 1000),
      StringLengthRule('category', 0, 50),
      StringLengthRule('instructions', 0, 2000),
    ],
    'TaskModel': [
      RequiredRule('name'),
      StringLengthRule('name', 1, 100),
      NumericRangeRule('priority', 1, 5),
      StringLengthRule('description', 0, 500),
      StringLengthRule('category', 0, 50),
    ],
    'ThemeModel': [
      RequiredRule('name'),
      StringLengthRule('name', 1, 50),
      CustomRule('colors', _validateThemeColors),
      StringLengthRule('description', 0, 200),
      StringLengthRule('category', 0, 30),
    ],
  };

  /// Validate a model instance
  static ValidationResult validate(BaseModel model) {
    final modelType = model.runtimeType.toString();
    final rules = _rules[modelType] ?? [];

    final errors = <String>[];
    final warnings = <String>[];

    // Apply built-in validation first
    if (!model.validate()) {
      errors.addAll(model.getValidationErrors());
    }

    // Apply custom rules
    for (final rule in rules) {
      final fieldValue = _getFieldValue(model, rule.fieldName);
      final error = rule.validate(fieldValue, model);
      if (error != null) {
        errors.add(error);
      }
    }

    // Add warnings for potential issues
    warnings.addAll(_generateWarnings(model));

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Validate a list of models
  static Map<String, ValidationResult> validateList(List<BaseModel> models) {
    final results = <String, ValidationResult>{};

    for (final model in models) {
      results[model.id] = validate(model);
    }

    return results;
  }

  /// Get validation rules for a model type
  static List<ValidationRule> getRules(String modelType) {
    return List.unmodifiable(_rules[modelType] ?? []);
  }

  /// Add a custom validation rule for a model type
  static void addRule(String modelType, ValidationRule rule) {
    _rules[modelType] ??= [];
    _rules[modelType]!.add(rule);
  }

  /// Remove a validation rule for a model type
  static void removeRule(String modelType, String fieldName) {
    _rules[modelType]?.removeWhere((rule) => rule.fieldName == fieldName);
  }

  /// Get field value from model using reflection-like approach
  static dynamic _getFieldValue(BaseModel model, String fieldName) {
    // This is a simplified approach - in a real implementation,
    // you might use reflection or code generation
    final modelMap = model.toMap();
    return modelMap[fieldName];
  }

  /// Generate warnings for potential issues
  static List<String> _generateWarnings(BaseModel model) {
    final warnings = <String>[];

    if (model is HabitModel) {
      if (model.streak > 365) {
        warnings.add(
          'Very long streak - consider celebrating this achievement!',
        );
      }
      if (model.priority == 5 && !model.isCompleted) {
        warnings.add('High priority habit is not completed');
      }
    } else if (model is ExerciseModel) {
      if (model.difficulty == 5 && model.timesCompleted == 0) {
        warnings.add('Very hard exercise has never been completed');
      }
      if (model.calories > 1000) {
        warnings.add('Very high calorie burn - verify this is correct');
      }
    } else if (model is TaskModel) {
      if (model.priority == 5 && !model.isCompleted) {
        warnings.add('High priority task is not completed');
      }
    }

    return warnings;
  }

  /// Validate color format
  static String? _validateColor(dynamic value, BaseModel model) {
    if (value == null) return null;

    final color = value.toString().trim();
    if (color.isEmpty) return null;

    // Check if it's a valid hex color
    final hexRegex = RegExp(r'^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$');
    if (!hexRegex.hasMatch(color)) {
      return 'color must be a valid hex color (e.g., #FF0000)';
    }
    return null;
  }

  /// Validate theme colors
  static String? _validateThemeColors(dynamic value, BaseModel model) {
    if (value == null) return null;

    if (value is! Map<String, dynamic>) {
      return 'colors must be a map';
    }

    final requiredColors = ['primary', 'secondary', 'background', 'surface'];
    for (final colorKey in requiredColors) {
      if (!value.containsKey(colorKey)) {
        return 'colors must include $colorKey';
      }
    }

    return null;
  }
}

/// Extension methods for easy validation
extension ModelValidationExtension on BaseModel {
  /// Validate this model instance
  ValidationResult get validation => ModelValidator.validate(this);

  /// Check if this model is valid
  bool get isValid => validation.isValid;

  /// Get validation errors for this model
  List<String> get validationErrors => validation.errors;

  /// Get validation warnings for this model
  List<String> get validationWarnings => validation.warnings;
}
