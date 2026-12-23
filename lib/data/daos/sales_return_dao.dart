import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/failure.dart';
import '../models/sales_return.dart';

class SalesReturnDao {
  final Future<Database> Function() _db;

  SalesReturnDao(this._db);

  Future<int> create(SalesReturn salesReturn) async {
    final db = await _db();

    return db.transaction<int>((txn) async {
      final returnMap = salesReturn.toMap()..remove('id');

      returnMap.remove('unit_cost');

      final returnId = await txn.insert('sales_returns', returnMap);

      for (final item in salesReturn.items) {
        final productRows = await txn.query(
          'products',
          columns: ['id', 'cost_price'],
          where: 'id = ?',
          whereArgs: [item.productId],
          limit: 1,
        );

        if (productRows.isEmpty) {
          throw NotFoundFailure(AppStrings.productNotFound(item.productName));
        }

        double unitCost =
            (productRows.first['cost_price'] as num?)?.toDouble() ?? 0;

        if (salesReturn.originalInvoiceId != null) {
          final invoiceId = salesReturn.originalInvoiceId!;

          final costRows = await txn.rawQuery(
            '''
            SELECT
              COALESCE(SUM(quantity * unit_cost), 0) AS total_cost,
              COALESCE(SUM(quantity), 0) AS total_quantity
            FROM sales_invoice_items
            WHERE invoice_id = ? AND product_id = ?
            ''',
            [invoiceId, item.productId],
          );

          final totalCost =
              (costRows.first['total_cost'] as num?)?.toDouble() ?? 0;
          final totalQuantity =
              (costRows.first['total_quantity'] as num?)?.toInt() ?? 0;

          if (totalQuantity == 0) {
            throw ValidationFailure(
              AppStrings.returnsNotInInvoice(item.productName),
            );
          }

          final returnedRows = await txn.rawQuery(
            '''
            SELECT COALESCE(SUM(sri.quantity), 0) AS returned
            FROM sales_return_items sri
            INNER JOIN sales_returns sr ON sr.id = sri.return_id
            WHERE sr.original_invoice_id = ? AND sri.product_id = ?
            ''',
            [invoiceId, item.productId],
          );

          final alreadyReturned =
              (returnedRows.first['returned'] as num?)?.toInt() ?? 0;
          final available = totalQuantity - alreadyReturned;

          if (item.quantity > available) {
            throw ValidationFailure(
              AppStrings.returnsExceedsSold(item.productName, available),
            );
          }

          unitCost = totalCost / totalQuantity;
        }

        await txn.insert('sales_return_items', {
          'return_id': returnId,
          'product_id': item.productId,
          'product_name': item.productName,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'unit_cost': unitCost,
          'subtotal': item.subtotal,
        });

        await txn.rawUpdate(
          'UPDATE products SET quantity = quantity + ? WHERE id = ?',
          [item.quantity, item.productId],
        );

        await txn.insert('stock_movements', {
          'product_id': item.productId,
          'type': 'sale_return',
          'quantity': item.quantity,
          'reference_id': returnId,
          'date': salesReturn.date.toIso8601String(),
          'notes': 'مرتجع مبيعات رقم ${salesReturn.returnNumber}',
        });
      }

      return returnId;
    });
  }
}