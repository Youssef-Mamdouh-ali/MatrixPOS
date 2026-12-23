import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class SettingsDao {
  final Future<Database> Function() _db;

  SettingsDao(this._db);

  Future<String?> get(String key) async {
    final db = await _db();
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> set(String key, String value) async {
    final db = await _db();
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}