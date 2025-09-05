import 'package:flutter/foundation.dart';

/// Base model class that provides common functionality for all models
abstract class BaseModel {
  /// Unique identifier for the model
  String get id;

  /// Creation timestamp
  DateTime get createdAt;

  /// Last update timestamp
  DateTime? get updatedAt;

  /// Convert model to Map for database storage
  Map<String, dynamic> toMap();

  /// Create model from Map (database row)
  static BaseModel fromMap(Map<String, dynamic> map) {
    throw UnimplementedError('fromMap must be implemented by subclasses');
  }

  /// Validate model data
  bool validate() {
    return true;
  }

  /// Get validation errors
  List<String> getValidationErrors() {
    return [];
  }

  /// Convert to JSON for API calls
  Map<String, dynamic> toJson() => toMap();

  /// Create from JSON
  static BaseModel fromJson(Map<String, dynamic> json) {
    throw UnimplementedError('fromJson must be implemented by subclasses');
  }

  /// Generate a unique ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Parse DateTime safely
  static DateTime? parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        debugPrint('Error parsing DateTime: $e');
        return null;
      }
    }
    return null;
  }

  /// Parse boolean safely
  static bool parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  /// Parse integer safely
  static int parseInteger(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Parse string safely
  static String parseString(dynamic value) {
    if (value is String) return value;
    if (value == null) return '';
    return value.toString();
  }

  @override
  String toString() {
    return '$runtimeType(id: $id)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BaseModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
