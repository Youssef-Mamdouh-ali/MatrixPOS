import 'package:sqflite_common_ffi/sqflite_ffi.dart';

typedef Migration = Future<void> Function(Database db);

final Map<int, Migration> migrations = {
  2: (db) async {
    await addColumnIfMissing(
      db,
      'sales_invoice_items',
      'unit_cost',
      'REAL NOT NULL DEFAULT 0',
    );
    await addColumnIfMissing(
      db,
      'sales_return_items',
      'unit_cost',
      'REAL NOT NULL DEFAULT 0',
    );
  },
  3: (db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  },
};

int get latestDatabaseVersion =>
    migrations.keys.fold(1, (max, v) => v > max ? v : max);

Future<void> runMigrations(Database db, int from, int to) async {
  for (var v = from + 1; v <= to; v++) {
    final migration = migrations[v];
    if (migration == null) {
      throw StateError('Migration for version $v is missing');
    }
    await migration(db);
  }
}

Future<bool> columnExists(
  DatabaseExecutor db,
  String table,
  String column,
) async {
  final columns = await db.rawQuery('PRAGMA table_info($table)');
  return columns.any((row) => row['name'] == column);
}

Future<void> addColumnIfMissing(
  DatabaseExecutor db,
  String table,
  String column,
  String definition,
) async {
  if (!await columnExists(db, table, column)) {
    await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
  }
}
