import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_backup.dart';
import 'migrations.dart';
import '../daos/category_dao.dart';
import '../daos/invoice_dao.dart';
import '../daos/product_dao.dart';
import '../daos/purchase_dao.dart';
import '../daos/sales_return_dao.dart';
import '../daos/settings_dao.dart';
import '../daos/stats_dao.dart';
class AppDatabase {
  AppDatabase._();

  late final CategoryDao categories = CategoryDao(() => database);
  late final ProductDao products = ProductDao(() => database);
  late final InvoiceDao invoices = InvoiceDao(() => database);
  late final PurchaseDao purchases = PurchaseDao(() => database);
  late final SalesReturnDao salesReturns = SalesReturnDao(() => database);
  late final StatsDao stats = StatsDao(() => database);
  late final SettingsDao settings = SettingsDao(() => database);

  static final AppDatabase instance = AppDatabase._();

  static Database? _database;

  static const String databaseDirectory = r'C:\MatrixPOS\Data';
  static const String databaseName = 'MatrixPOS.db';

  static int get databaseVersion => latestDatabaseVersion;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final directory = Directory(databaseDirectory);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final path = join(directory.path, databaseName);

    await DatabaseBackup.backupIfUpgradeNeeded(
      dbPath: path,
      targetVersion: databaseVersion,
    );

    return databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onConfigure: _onConfigure,
      ),
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await runMigrations(db, oldVersion, newVersion);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        barcode TEXT NOT NULL UNIQUE,
        price REAL NOT NULL,
        cost_price REAL NOT NULL DEFAULT 0,
        quantity INTEGER NOT NULL DEFAULT 0,
        category_id INTEGER,
        min_quantity_alert INTEGER NOT NULL DEFAULT 5,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id)
          ON DELETE SET NULL ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sales_invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT NOT NULL UNIQUE,
        customer_id INTEGER,
        date TEXT NOT NULL,
        total REAL NOT NULL,
        discount REAL NOT NULL DEFAULT 0,
        paid_amount REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (customer_id) REFERENCES customers(id)
          ON DELETE SET NULL ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE sales_invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        unit_cost REAL NOT NULL DEFAULT 0,
        subtotal REAL NOT NULL,
        FOREIGN KEY (invoice_id) REFERENCES sales_invoices(id)
          ON DELETE CASCADE ON UPDATE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id)
          ON DELETE RESTRICT ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE purchase_invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT NOT NULL UNIQUE,
        supplier_id INTEGER,
        date TEXT NOT NULL,
        total REAL NOT NULL,
        discount REAL NOT NULL DEFAULT 0,
        paid_amount REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
          ON DELETE SET NULL ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE purchase_invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_cost REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (invoice_id) REFERENCES purchase_invoices(id)
          ON DELETE CASCADE ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE sales_returns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        return_number TEXT NOT NULL UNIQUE,
        original_invoice_id INTEGER,
        date TEXT NOT NULL,
        unit_cost REAL NOT NULL DEFAULT 0,
        total REAL NOT NULL,
        reason TEXT,
        FOREIGN KEY (original_invoice_id) REFERENCES sales_invoices(id)
          ON DELETE SET NULL ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE sales_return_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        return_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        unit_cost REAL NOT NULL DEFAULT 0,
        subtotal REAL NOT NULL,
        FOREIGN KEY (return_id) REFERENCES sales_returns(id)
          ON DELETE CASCADE ON UPDATE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id)
          ON DELETE RESTRICT ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        reference_id INTEGER,
        date TEXT NOT NULL,
        notes TEXT,
        FOREIGN KEY (product_id) REFERENCES products(id)
          ON DELETE RESTRICT ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_products_category ON products(category_id)',
    );
    await db.execute(
      'CREATE INDEX idx_products_active ON products(is_active)',
    );
    await db.execute(
      'CREATE INDEX idx_sales_invoices_date ON sales_invoices(date)',
    );
    await db.execute(
      'CREATE INDEX idx_purchase_invoices_date ON purchase_invoices(date)',
    );
    await db.execute(
      'CREATE INDEX idx_sales_returns_date ON sales_returns(date)',
    );
    await db.execute(
      'CREATE INDEX idx_stock_movements_product ON stock_movements(product_id)',
    );
    await db.execute(
      'CREATE INDEX idx_stock_movements_date ON stock_movements(date)',
    );
  }

}
