import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialize database factory based on platform
    if (kIsWeb) {
      // Web platform - use default factory
      debugPrint('🌐 Using web database factory');
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // Desktop platforms - use FFI factory
      debugPrint('🖥️ Using FFI database factory for desktop');
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    } else {
      // Mobile platforms - use default factory
      debugPrint('📱 Using mobile database factory');
    }

    String path = join(await getDatabasesPath(), 'habit_tracker.db');
    debugPrint('🗄️ Database path: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    debugPrint('🆕 Creating database tables');

    // Create habits table with enhanced fields
    await db.execute('''
      CREATE TABLE habits (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        completed_at TEXT,
        description TEXT,
        category TEXT,
        priority INTEGER NOT NULL DEFAULT 3,
        is_archived INTEGER NOT NULL DEFAULT 0,
        color TEXT,
        streak INTEGER NOT NULL DEFAULT 0,
        last_completed_date TEXT
      )
    ''');

    // Create exercises table
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        image_url TEXT NOT NULL,
        time TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        description TEXT,
        category TEXT,
        difficulty INTEGER NOT NULL DEFAULT 3,
        calories INTEGER NOT NULL DEFAULT 0,
        instructions TEXT,
        tags TEXT,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        times_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create tasks table
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        time TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        description TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        priority INTEGER NOT NULL DEFAULT 3,
        category TEXT
      )
    ''');

    // Create themes table
    await db.execute('''
      CREATE TABLE themes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        colors TEXT NOT NULL,
        is_dark_oriented INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        description TEXT,
        is_default INTEGER NOT NULL DEFAULT 0,
        category TEXT
      )
    ''');

    // Create habit_strength table for tracking daily completion rates
    await db.execute('''
      CREATE TABLE habit_strength (
        date TEXT PRIMARY KEY,
        strength TEXT NOT NULL
      )
    ''');

    // Create habit_completion_history table for tracking individual habit completions
    await db.execute('''
      CREATE TABLE habit_completion_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_name TEXT NOT NULL,
        date TEXT NOT NULL,
        is_completed INTEGER NOT NULL,
        UNIQUE(habit_name, date)
      )
    ''');

    // Create app_settings table for storing app configuration
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_habits_category ON habits(category)');
    await db.execute('CREATE INDEX idx_habits_priority ON habits(priority)');
    await db.execute('CREATE INDEX idx_habits_archived ON habits(is_archived)');
    await db.execute(
      'CREATE INDEX idx_exercises_category ON exercises(category)',
    );
    await db.execute(
      'CREATE INDEX idx_exercises_difficulty ON exercises(difficulty)',
    );
    await db.execute(
      'CREATE INDEX idx_exercises_favorite ON exercises(is_favorite)',
    );
    await db.execute('CREATE INDEX idx_tasks_category ON tasks(category)');
    await db.execute('CREATE INDEX idx_tasks_priority ON tasks(priority)');
    await db.execute('CREATE INDEX idx_tasks_completed ON tasks(is_completed)');
    await db.execute('CREATE INDEX idx_themes_default ON themes(is_default)');

    debugPrint('✅ Database tables created successfully');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('🔄 Upgrading database from version $oldVersion to $newVersion');

    // Add migration logic here when needed
    if (oldVersion < 1) {
      // Future migrations can be added here
    }
  }

  // Helper method to get a value from app_settings
  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first['value'] as String?;
    }
    return null;
  }

  // Helper method to set a value in app_settings
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('app_settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Helper method to get setting with default value
  Future<String> getSettingWithDefault(String key, String defaultValue) async {
    final value = await getSetting(key);
    return value ?? defaultValue;
  }

  // Close database connection
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  // Clear all data (for testing or reset)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('habits');
    await db.delete('habit_strength');
    await db.delete('habit_completion_history');
    await db.delete('app_settings');
    debugPrint('🗑️ All data cleared from database');
  }
}
