import 'package:MatrixPOS/core/errors/failure.dart';
import 'package:MatrixPOS/data/daos/invoice_dao.dart';
import 'package:MatrixPOS/data/daos/product_dao.dart';
import 'package:MatrixPOS/data/daos/sales_return_dao.dart';
import 'package:MatrixPOS/data/daos/stats_dao.dart';
import 'package:MatrixPOS/data/models/invoice.dart';
import 'package:MatrixPOS/data/models/product.dart';
import 'package:MatrixPOS/data/models/sales_return.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> _openDb() async {
  final db = await databaseFactory.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, v) async {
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
            created_at TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE sales_invoices (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            invoice_number TEXT NOT NULL UNIQUE,
            customer_id INTEGER,
            date TEXT NOT NULL,
            total REAL NOT NULL,
            discount REAL NOT NULL DEFAULT 0,
            paid_amount REAL NOT NULL DEFAULT 0
          )''');
        await db.execute('''
          CREATE TABLE sales_invoice_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            invoice_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            product_name TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            unit_price REAL NOT NULL,
            unit_cost REAL NOT NULL DEFAULT 0,
            subtotal REAL NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE stock_movements (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER NOT NULL,
            type TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            reference_id INTEGER,
            date TEXT NOT NULL,
            notes TEXT
          )''');
        await db.execute('''
          CREATE TABLE purchase_invoices (
            id INTEGER PRIMARY KEY AUTOINCREMENT, invoice_number TEXT,
            supplier_id INTEGER, date TEXT, total REAL,
            discount REAL DEFAULT 0, paid_amount REAL DEFAULT 0)''');
        await db.execute('''
          CREATE TABLE sales_returns (
            id INTEGER PRIMARY KEY AUTOINCREMENT, return_number TEXT,
            original_invoice_id INTEGER, date TEXT, total REAL, reason TEXT)''');
        await db.execute('''
          CREATE TABLE sales_return_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT, return_id INTEGER,
            product_id INTEGER, product_name TEXT, quantity INTEGER,
            unit_price REAL, unit_cost REAL DEFAULT 0, subtotal REAL)''');
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT,
            amount REAL, date TEXT, notes TEXT)''');
      },
    ),
  );
  return db;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('بيع منتج: ينقص المخزون ويسجل التكلفة وقت البيع', () async {
    final db = await _openDb();
    final products = ProductDao(() async => db);
    final invoices = InvoiceDao(() async => db);

    await products.insert(Product(
      name: 'ديتول',
      barcode: '111',
      price: 30,
      costPrice: 20,
      quantity: 10,
    ));

    await invoices.create(Invoice(
      invoiceNumber: 'T-1',
      date: DateTime.now(),
      total: 90,
      paidAmount: 90,
      items: [
        InvoiceItem(
          productId: 1,
          productName: 'ديتول',
          quantity: 3,
          unitPrice: 30,
        ),
      ],
    ));

    final p = await products.getByBarcode('111');
    expect(p!.quantity, 7);

    final items = await invoices.getItems(1);
    expect(items.first.unitCost, 20);

    await db.close();
  });

  test('منع السالب: مخزون ناقص يرمي InsufficientStockFailure ويعمل rollback',
      () async {
    final db = await _openDb();
    final products = ProductDao(() async => db);
    final invoices = InvoiceDao(() async => db, allowNegativeStock: false);

    await products.insert(Product(
      name: 'كلور',
      barcode: '222',
      price: 10,
      quantity: 2,
    ));

    await expectLater(
      invoices.create(Invoice(
        invoiceNumber: 'T-2',
        date: DateTime.now(),
        total: 50,
        paidAmount: 50,
        items: [
          InvoiceItem(
            productId: 1,
            productName: 'كلور',
            quantity: 5,
            unitPrice: 10,
          ),
        ],
      )),
      throwsA(isA<InsufficientStockFailure>()),
    );

    expect(await invoices.getAll(), isEmpty);
    expect((await products.getByBarcode('222'))!.quantity, 2);

    await db.close();
  });

  test('السماح بالسالب: البيع أكتر من المخزون يخلي الكمية بالسالب', () async {
    final db = await _openDb();
    final products = ProductDao(() async => db);
    final invoices = InvoiceDao(() async => db, allowNegativeStock: true);

    await products.insert(Product(
      name: 'منعم',
      barcode: '555',
      price: 10,
      costPrice: 6,
      quantity: 2,
    ));

    await invoices.create(Invoice(
      invoiceNumber: 'T-5',
      date: DateTime.now(),
      total: 50,
      paidAmount: 50,
      items: [
        InvoiceItem(
          productId: 1,
          productName: 'منعم',
          quantity: 5,
          unitPrice: 10,
        ),
      ],
    ));

    expect((await products.getByBarcode('555'))!.quantity, -3);
    expect(await invoices.getAll(), hasLength(1));

    await db.close();
  });

  test('الإحصائيات: gross_profit = صافي المبيعات - التكلفة', () async {
    final db = await _openDb();
    final products = ProductDao(() async => db);
    final invoices = InvoiceDao(() async => db);
    final stats = StatsDao(() async => db);

    await products.insert(Product(
      name: 'صابون',
      barcode: '333',
      price: 10,
      costPrice: 6,
      quantity: 100,
    ));

    await invoices.create(Invoice(
      invoiceNumber: 'T-3',
      date: DateTime.now(),
      total: 100,
      paidAmount: 100,
      items: [
        InvoiceItem(
          productId: 1,
          productName: 'صابون',
          quantity: 10,
          unitPrice: 10,
        ),
      ],
    ));

    final today = DateTime.now();
    final result = await stats.getStatistics(from: today, to: today);

    expect(result['sales_total'], 100);
    expect(result['cost_of_goods_sold'], 60);
    expect(result['gross_profit'], 40);
    expect(result['net_profit'], 40);

    await db.close();
  });

  test('مرتجع أكبر من المباع يرفض، والمسموح يعدي', () async {
    final db = await _openDb();
    final products = ProductDao(() async => db);
    final invoices = InvoiceDao(() async => db);
    final returns = SalesReturnDao(() async => db);

    await products.insert(Product(
      name: 'شامبو',
      barcode: '444',
      price: 20,
      costPrice: 12,
      quantity: 10,
    ));

    await invoices.create(Invoice(
      invoiceNumber: 'T-4',
      date: DateTime.now(),
      total: 60,
      paidAmount: 60,
      items: [
        InvoiceItem(
          productId: 1,
          productName: 'شامبو',
          quantity: 3,
          unitPrice: 20,
        ),
      ],
    ));

    SalesReturn make(int qty, String number) => SalesReturn(
          returnNumber: number,
          originalInvoiceId: 1,
          date: DateTime.now(),
          items: [
            SalesReturnItem(
              productId: 1,
              productName: 'شامبو',
              quantity: qty,
              unitPrice: 20,
            ),
          ],
        );

    await expectLater(
      returns.create(make(4, 'R-1')),
      throwsA(isA<ValidationFailure>()),
    );

    await returns.create(make(2, 'R-2'));

    await expectLater(
      returns.create(make(2, 'R-3')),
      throwsA(isA<ValidationFailure>()),
    );

    await db.close();
  });
}
