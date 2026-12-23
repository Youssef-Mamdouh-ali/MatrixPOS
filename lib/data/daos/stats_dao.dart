import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class StatsDao {
  final Future<Database> Function() _db;

  StatsDao(this._db);

  Future<Map<String, dynamic>> getStatistics({
    required DateTime from,
    required DateTime to,
  }) async {
    final db = await _db();

    final start = DateTime(from.year, from.month, from.day);
    final endExclusive =
    DateTime(to.year, to.month, to.day).add(const Duration(days: 1));

    final startText = start.toIso8601String();
    final endText = endExclusive.toIso8601String();

    final sales = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(total), 0) AS total,
        COALESCE(SUM(discount), 0) AS discounts,
        COALESCE(SUM(paid_amount), 0) AS collected,
        COUNT(*) AS invoice_count
      FROM sales_invoices
      WHERE date >= ? AND date < ?
      ''',
      [startText, endText],
    );

    final purchases = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(total), 0) AS total,
        COUNT(*) AS invoice_count
      FROM purchase_invoices
      WHERE date >= ? AND date < ?
      ''',
      [startText, endText],
    );

    final returns = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(total), 0) AS total,
        COUNT(*) AS return_count
      FROM sales_returns
      WHERE date >= ? AND date < ?
      ''',
      [startText, endText],
    );

    final expenses = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) AS total
      FROM expenses
      WHERE date >= ? AND date < ?
      ''',
      [startText, endText],
    );

    final products = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS product_count,
        COALESCE(SUM(
          CASE WHEN quantity <= min_quantity_alert THEN 1 ELSE 0 END
        ), 0) AS low_stock_count
      FROM products
      WHERE is_active = 1
      ''',
    );

    final salesCosts = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(sii.quantity * sii.unit_cost), 0) AS total
      FROM sales_invoice_items sii
      INNER JOIN sales_invoices si ON si.id = sii.invoice_id
      WHERE si.date >= ? AND si.date < ?
      ''',
      [startText, endText],
    );

    final returnCosts = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(sri.quantity * sri.unit_cost), 0) AS total
      FROM sales_return_items sri
      INNER JOIN sales_returns sr ON sr.id = sri.return_id
      WHERE sr.date >= ? AND sr.date < ?
      ''',
      [startText, endText],
    );

    final missingCostRows = await db.rawQuery(
      '''
      SELECT COUNT(*) AS item_count
      FROM sales_invoice_items sii
      INNER JOIN sales_invoices si ON si.id = sii.invoice_id
      WHERE si.date >= ? AND si.date < ? AND sii.unit_cost = 0
      ''',
      [startText, endText],
    );

    final dailySales = await db.rawQuery(
      '''
      SELECT substr(date, 1, 10) AS day,
             COALESCE(SUM(total), 0) AS total
      FROM sales_invoices
      WHERE date >= ? AND date < ?
      GROUP BY substr(date, 1, 10)
      ORDER BY day ASC
      ''',
      [startText, endText],
    );

    final dailyReturns = await db.rawQuery(
      '''
      SELECT substr(date, 1, 10) AS day,
             COALESCE(SUM(total), 0) AS total
      FROM sales_returns
      WHERE date >= ? AND date < ?
      GROUP BY substr(date, 1, 10)
      ORDER BY day ASC
      ''',
      [startText, endText],
    );

    final dailyTotals = <String, double>{};

    for (final row in dailySales) {
      dailyTotals[row['day'] as String] =
          (row['total'] as num?)?.toDouble() ?? 0;
    }

    for (final row in dailyReturns) {
      final day = row['day'] as String;
      final amount = (row['total'] as num?)?.toDouble() ?? 0;
      dailyTotals[day] = (dailyTotals[day] ?? 0) - amount;
    }

    final chartData = dailyTotals.entries
        .map((entry) => <String, dynamic>{
      'day': entry.key,
      'total': entry.value,
    })
        .toList()
      ..sort(
            (a, b) => (a['day'] as String).compareTo(b['day'] as String),
      );

    final topProducts = await db.rawQuery(
      '''
      SELECT sii.product_name AS name,
             SUM(sii.quantity) AS quantity,
             SUM(sii.subtotal) AS total
      FROM sales_invoice_items sii
      INNER JOIN sales_invoices si ON si.id = sii.invoice_id
      WHERE si.date >= ? AND si.date < ?
      GROUP BY sii.product_id
      ORDER BY quantity DESC
      LIMIT 5
      ''',
      [startText, endText],
    );

    double numberValue(Map<String, Object?> row, String key) {
      return (row[key] as num?)?.toDouble() ?? 0;
    }

    int intValue(Map<String, Object?> row, String key) {
      return (row[key] as num?)?.toInt() ?? 0;
    }

    final salesTotal = numberValue(sales.first, 'total');
    final returnsTotal = numberValue(returns.first, 'total');
    final salesCost = numberValue(salesCosts.first, 'total');
    final returnedCost = numberValue(returnCosts.first, 'total');
    final expensesTotal = numberValue(expenses.first, 'total');

    final netSales = salesTotal - returnsTotal;
    final netCostOfGoodsSold = salesCost - returnedCost;
    final grossProfit = netSales - netCostOfGoodsSold;
    final netProfit = grossProfit - expensesTotal;

    return {
      'sales_total': salesTotal,
      'sales_discounts': numberValue(sales.first, 'discounts'),
      'collected_total': numberValue(sales.first, 'collected'),
      'sales_invoice_count': intValue(sales.first, 'invoice_count'),
      'purchases_total': numberValue(purchases.first, 'total'),
      'purchase_invoice_count': intValue(purchases.first, 'invoice_count'),
      'returns_total': returnsTotal,
      'return_count': intValue(returns.first, 'return_count'),
      'net_sales': netSales,
      'expenses_total': expensesTotal,
      'product_count': intValue(products.first, 'product_count'),
      'low_stock_count': intValue(products.first, 'low_stock_count'),
      'cost_of_goods_sold': salesCost,
      'returned_cost': returnedCost,
      'net_cost_of_goods_sold': netCostOfGoodsSold,
      'gross_profit': grossProfit,
      'net_profit': netProfit,
      'sales_lines_with_zero_cost':
      intValue(missingCostRows.first, 'item_count'),
      'daily_sales': chartData,
      'top_products': topProducts,
    };
  }
}