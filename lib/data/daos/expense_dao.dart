import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/expense.dart';

class ExpenseDao {
  final Future<Database> Function() _db;

  ExpenseDao(this._db);

  Future<List<Expense>> getBetween(DateTime from, DateTime to) async {
    final db = await _db();
    final rows = await db.query(
      'expenses',
      where: 'date >= ? AND date < ?',
      whereArgs: [from.toIso8601String(), to.toIso8601String()],
      orderBy: 'date DESC',
    );
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> insert(Expense expense) async {
    final db = await _db();
    await db.insert('expenses', expense.toMap());
  }

  Future<void> delete(int id) async {
    final db = await _db();
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
