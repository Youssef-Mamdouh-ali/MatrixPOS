import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/category.dart';

class CategoryDao {
  final Future<Database> Function() _db;

  CategoryDao(this._db);

  Future<List<Category>> getAll() async {
    final db = await _db();
    final result = await db.query(
      'categories',
      orderBy: 'name ASC',
    );
    return result.map(Category.fromMap).toList();
  }

  Future<int> insert(Category category) async {
    final db = await _db();
    return db.insert('categories', category.toMap());
  }

  Future<int> update(Category category) async {
    final db = await _db();
    return db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _db();
    return db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}