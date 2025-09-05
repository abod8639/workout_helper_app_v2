import 'package:flutter_test/flutter_test.dart';
import 'package:workout_helper_app_v2/data/database_helper.dart';

void main() {
  group('Database Tests', () {
    test('Database initialization should work', () async {
      final dbHelper = DatabaseHelper();
      final db = await dbHelper.database;

      expect(db, isNotNull);
      expect(db.path, isNotEmpty);

      // Test table creation
      final tables = await db.rawQuery(
        'SELECT name FROM sqlite_master WHERE type="table"',
      );

      expect(tables.length, greaterThan(0));

      // Check if our tables exist
      final tableNames = tables.map((e) => e['name'] as String).toList();
      expect(tableNames, contains('habits'));
      expect(tableNames, contains('habit_strength'));
      expect(tableNames, contains('habit_completion_history'));
      expect(tableNames, contains('app_settings'));

      await dbHelper.close();
    });
  });
}
