import 'package:flutter/material.dart';
import 'package:workout_helper_app_v2/models/base_model.dart';

class ThemeModel extends BaseModel {
  @override
  final String id;
  String name;
  Map<String, Color> colors;
  bool isDarkOriented;
  @override
  final DateTime createdAt;
  @override
  DateTime? updatedAt;
  String? description;
  bool isDefault;
  String? category;

  ThemeModel({
    String? id,
    required this.name,
    required this.colors,
    required this.isDarkOriented,
    DateTime? createdAt,
    this.updatedAt,
    this.description,
    this.isDefault = false,
    this.category,
  }) : id = id ?? BaseModel.generateId(),
       createdAt = createdAt ?? DateTime.now();

  factory ThemeModel.fromMap(Map<String, dynamic> map) {
    // Parse colors from hex strings
    final colorsMap = <String, Color>{};
    final colorsData = map['colors'] as Map<String, dynamic>? ?? {};
    colorsData.forEach((key, value) {
      if (value is String) {
        colorsMap[key] = Color(int.parse(value.replaceFirst('#', '0x')));
      }
    });

    return ThemeModel(
      id: BaseModel.parseString(map['id']),
      name: BaseModel.parseString(map['name']),
      colors: colorsMap,
      isDarkOriented: BaseModel.parseBool(map['is_dark_oriented']),
      createdAt: BaseModel.parseDateTime(map['created_at']) ?? DateTime.now(),
      updatedAt: BaseModel.parseDateTime(map['updated_at']),
      description: BaseModel.parseString(map['description']),
      isDefault: BaseModel.parseBool(map['is_default']),
      category: BaseModel.parseString(map['category']),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    // Convert colors to hex strings
    final colorsMap = <String, String>{};
    colors.forEach((key, color) {
      colorsMap[key] =
          '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
    });

    return {
      'id': id,
      'name': name,
      'colors': colorsMap,
      'is_dark_oriented': isDarkOriented ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'description': description,
      'is_default': isDefault ? 1 : 0,
      'category': category,
    };
  }

  factory ThemeModel.fromJson(Map<String, dynamic> json) =>
      ThemeModel.fromMap(json);

  @override
  bool validate() {
    return name.trim().isNotEmpty &&
        colors.isNotEmpty &&
        colors.containsKey('primary') &&
        colors.containsKey('secondary') &&
        colors.containsKey('background') &&
        colors.containsKey('surface');
  }

  @override
  List<String> getValidationErrors() {
    final errors = <String>[];
    if (name.trim().isEmpty) {
      errors.add('Theme name cannot be empty');
    }
    if (colors.isEmpty) {
      errors.add('Theme must have colors defined');
    }
    if (!colors.containsKey('primary')) {
      errors.add('Theme must have a primary color');
    }
    if (!colors.containsKey('secondary')) {
      errors.add('Theme must have a secondary color');
    }
    if (!colors.containsKey('background')) {
      errors.add('Theme must have a background color');
    }
    if (!colors.containsKey('surface')) {
      errors.add('Theme must have a surface color');
    }
    return errors;
  }

  // Business logic methods
  void updateName(String newName) {
    name = newName;
    updatedAt = DateTime.now();
  }

  void updateDescription(String? newDescription) {
    description = newDescription;
    updatedAt = DateTime.now();
  }

  void setAsDefault() {
    isDefault = true;
    updatedAt = DateTime.now();
  }

  void unsetAsDefault() {
    isDefault = false;
    updatedAt = DateTime.now();
  }

  void updateColor(String colorKey, Color color) {
    colors[colorKey] = color;
    updatedAt = DateTime.now();
  }

  // Getters for computed properties
  bool get hasDescription => description != null && description!.isNotEmpty;
  bool get hasCategory => category != null && category!.isNotEmpty;
  String get displayName => name.trim();

  // Color getters with fallbacks
  Color get primary => colors['primary'] ?? Colors.blue;
  Color get secondary => colors['secondary'] ?? Colors.green;
  Color get background => colors['background'] ?? Colors.white;
  Color get surface => colors['surface'] ?? Colors.grey[100]!;
  Color get error => colors['error'] ?? Colors.red;
  Color get onPrimary => colors['onPrimary'] ?? Colors.white;
  Color get onSecondary => colors['onSecondary'] ?? Colors.white;
  Color get onBackground => colors['onBackground'] ?? Colors.black;
  Color get onSurface => colors['onSurface'] ?? Colors.black;
  Color get onError => colors['onError'] ?? Colors.white;

  // Create a ColorScheme from the theme
  ColorScheme get colorScheme {
    return ColorScheme(
      brightness: isDarkOriented ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      error: error,
      onError: onError,
      surface: surface,
      onSurface: onSurface,
    );
  }
}
