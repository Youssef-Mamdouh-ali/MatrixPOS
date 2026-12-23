import 'package:intl/intl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/constants/app_config.dart';
import '../../core/constants/app_strings.dart';
import '../../core/errors/failure.dart';
import '../models/invoice.dart';

class InvoiceDao {
  final Future<Database> Function() _db;
  final bool allowNegativeStock;

  InvoiceDao(this._db,
      {this.allowNegativeStock = AppConfig.allowNegativeStock});

  Future<int> create(Invoice invoice) async {
    final db = await _db();

    return db.transaction<int>((txn) async {
      final invoiceId = await txn.insert('sales_invoices', {
        'invoice_number': invoice.invoiceNumber,
        'date': invoice.date.toIso8601String(),
        'total': invoice.total,
        'discount': invoice.discount,
        'paid_amount': invoice.paidAmount,
      });

      for (final item in invoice.items) {
        final productRows = await txn.query(
          'products',
          columns: ['id', 'name', 'quantity', 'cost_price'],
          where: 'id = ? AND is_active = ?',
          whereArgs: [item.productId, 1],
          limit: 1,
        );

        if (productRows.isEmpty) {
          throw NotFoundFailure(
            AppStrings.productNotFoundOrInactive(item.productName),
          );
        }

        final product = productRows.first;
        final currentQuantity = (product['quantity'] as num).toInt();

        if (!allowNegativeStock && currentQuantity < item.quantity) {
          throw InsufficientStockFailure(item.productName);
        }

        final unitCost = (product['cost_price'] as num?)?.toDouble() ?? 0;

        await txn.insert('sales_invoice_items', {
          'invoice_id': invoiceId,
          'product_id': item.productId,
          'product_name': item.productName,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'unit_cost': unitCost,
          'subtotal': item.subtotal,
        });

        await txn.update(
          'products',
          {'quantity': currentQuantity - item.quantity},
          where: 'id = ?',
          whereArgs: [item.productId],
        );

        await txn.insert('stock_movements', {
          'product_id': item.productId,
          'type': 'sale',
          'quantity': -item.quantity,
          'reference_id': invoiceId,
          'date': invoice.date.toIso8601String(),
          'notes': 'بيع - فاتورة رقم ${invoice.invoiceNumber}',
        });
      }

      return invoiceId;
    });
  }

  Future<List<Invoice>> getAll({DateTime? from, DateTime? to}) async {
    final db = await _db();

    String? where;
    List<Object?>? whereArgs;

    if (from != null && to != null) {
      where = 'date >= ? AND date < ?';
      whereArgs = [from.toIso8601String(), to.toIso8601String()];
    } else if (from != null) {
      where = 'date >= ?';
      whereArgs = [from.toIso8601String()];
    } else if (to != null) {
      where = 'date < ?';
      whereArgs = [to.toIso8601String()];
    }

    final result = await db.query(
      'sales_invoices',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'date DESC',
    );

    return result
        .map((map) => Invoice(
              id: map['id'] as int?,
              invoiceNumber: map['invoice_number'] as String,
              date: DateTime.parse(map['date'] as String),
              total: (map['total'] as num).toDouble(),
              discount: (map['discount'] as num?)?.toDouble() ?? 0,
              paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
              items: const [],
            ))
        .toList();
  }

  Future<List<InvoiceItem>> getItems(int invoiceId) async {
    final db = await _db();
    final result = await db.query(
      'sales_invoice_items',
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
      orderBy: 'id ASC',
    );

    return result
        .map((map) => InvoiceItem(
              id: map['id'] as int?,
              invoiceId: map['invoice_id'] as int?,
              productId: map['product_id'] as int,
              productName: map['product_name'] as String,
              quantity: map['quantity'] as int,
              unitPrice: (map['unit_price'] as num).toDouble(),
              unitCost: (map['unit_cost'] as num?)?.toDouble() ?? 0,
            ))
        .toList();
  }

  Future<double> getTodayTotal() async {
    final db = await _db();
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(total), 0) AS total
      FROM sales_invoices
      WHERE date >= ? AND date < ?
      ''',
      [start.toIso8601String(), end.toIso8601String()],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<String> nextNumber(DateTime now) async {
    final db = await _db();
    final base = DateFormat('yyyyMMdd-HHmmss').format(now);

    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM sales_invoices '
      'WHERE invoice_number = ? OR invoice_number LIKE ?',
      [base, '$base-%'],
    );

    final count = (rows.first['c'] as num?)?.toInt() ?? 0;
    return count == 0 ? base : '$base-${count + 1}';
  }

  Future<Invoice?> getByNumber(String invoiceNumber) async {
    final db = await _db();
    final result = await db.query(
      'sales_invoices',
      where: 'invoice_number = ?',
      whereArgs: [invoiceNumber],
      limit: 1,
    );

    if (result.isEmpty) return null;

    final map = result.first;
    return Invoice(
      id: map['id'] as int?,
      invoiceNumber: map['invoice_number'] as String,
      date: DateTime.parse(map['date'] as String),
      total: (map['total'] as num).toDouble(),
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
    );
  }
}
