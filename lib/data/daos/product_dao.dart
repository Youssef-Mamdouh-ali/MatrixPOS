import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/product.dart';

class ProductDao {
  final Future<Database> Function() _db;

  ProductDao(this._db);

  Future<List<Product>> getAll() async {
    final db = await _db();
    final result = await db.query(
      'products',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );
    return result.map(Product.fromMap).toList();
  }

  Future<List<Product>> getInactive() async {
    final db = await _db();
    final result = await db.query(
      'products',
      where: 'is_active = ?',
      whereArgs: [0],
      orderBy: 'name ASC',
    );
    return result.map(Product.fromMap).toList();
  }

  Future<List<Product>> search(String query) async {
    final db = await _db();
    final result = await db.query(
      'products',
      where: 'is_active = ? AND (name LIKE ? OR barcode LIKE ?)',
      whereArgs: [1, '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return result.map(Product.fromMap).toList();
  }

  Future<Product?> getByBarcode(String barcode) async {
    final db = await _db();
    final result = await db.query(
      'products',
      where: 'barcode = ? AND is_active = ?',
      whereArgs: [barcode, 1],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  Future<Product?> findAnyByBarcode(String barcode) async {
    final db = await _db();
    final result = await db.query(
      'products',
      where: 'barcode = ?',
      whereArgs: [barcode],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  Future<int> insert(Product product) async {
    final db = await _db();
    final map = product.toMap();
    map.remove('id');
    map['created_at'] = DateTime.now().toIso8601String();

    return db.insert('products', map);
  }

  Future<int> update(Product product) async {
    final db = await _db();
    final map = product.toMap();
    map.remove('id');
    map.remove('created_at');

    return db.update(
      'products',
      map,
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> softDelete(int id) async {
    final db = await _db();
    return db.update(
      'products',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restore(int id) async {
    final db = await _db();
    return db.update(
      'products',
      {'is_active': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Product>> getLowStock() async {
    final db = await _db();
    final result = await db.query(
      'products',
      where: 'is_active = ? AND quantity <= min_quantity_alert',
      whereArgs: [1],
      orderBy: 'quantity ASC',
    );
    return result.map(Product.fromMap).toList();
  }


  Future<List<Product>> getByCategory(int categoryId) async {
    final db = await _db();
    final result = await db.query(
      'products',
      where: 'is_active = ? AND category_id = ?',
      whereArgs: [1, categoryId],
      orderBy: 'name ASC',
    );
    return result.map(Product.fromMap).toList();
  }
}
