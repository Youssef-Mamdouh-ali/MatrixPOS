import 'package:MatrixPOS/data/models/statistics_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromMap: القيم الناقصة تبقى صفر والأيام تتحول صح', () {
    final s = StatisticsSummary.fromMap({
      'sales_total': 100,
      'gross_profit': 40.5,
      'sales_invoice_count': 3,
      'daily_sales': [
        {'day': '2026-12-01', 'total': 100},
      ],
    });

    expect(s.salesTotal, 100.0);
    expect(s.grossProfit, 40.5);
    expect(s.salesInvoiceCount, 3);
    expect(s.expensesTotal, 0);
    expect(s.dailySales.single.day, '2026-12-01');
    expect(s.dailySales.single.total, 100.0);
  });
}