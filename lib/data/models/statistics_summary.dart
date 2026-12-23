class DailySales {
  final String day;
  final double total;

  const DailySales({required this.day, required this.total});
}

class TopProduct {
  final String name;
  final int quantity;
  final double total;

  const TopProduct({
    required this.name,
    required this.quantity,
    required this.total,
  });
}

class StatisticsSummary {
  final double salesTotal;
  final double salesDiscounts;
  final double collectedTotal;
  final int salesInvoiceCount;
  final double purchasesTotal;
  final int purchaseInvoiceCount;
  final double returnsTotal;
  final int returnCount;
  final double netSales;
  final double expensesTotal;
  final int productCount;
  final int lowStockCount;
  final double costOfGoodsSold;
  final double returnedCost;
  final double grossProfit;
  final double netProfit;
  final List<DailySales> dailySales;
  final List<TopProduct> topProducts;

  final int linesWithoutCost;

  const StatisticsSummary({
    required this.salesTotal,
    required this.salesDiscounts,
    required this.collectedTotal,
    required this.salesInvoiceCount,
    required this.purchasesTotal,
    required this.purchaseInvoiceCount,
    required this.returnsTotal,
    required this.returnCount,
    required this.netSales,
    required this.expensesTotal,
    required this.productCount,
    required this.lowStockCount,
    required this.costOfGoodsSold,
    required this.returnedCost,
    required this.grossProfit,
    required this.netProfit,
    required this.dailySales,
    required this.topProducts,
    required this.linesWithoutCost,
  });

  static double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
  static int _i(Object? v) => (v as num?)?.toInt() ?? 0;

  factory StatisticsSummary.fromMap(Map<String, dynamic> map) {
    final days = (map['daily_sales'] as List? ?? const []).map((e) {
      final m = e as Map;
      return DailySales(day: m['day'] as String, total: _d(m['total']));
    }).toList();

    final top = (map['top_products'] as List? ?? const []).map((e) {
      final m = e as Map;
      return TopProduct(
        name: m['name'] as String,
        quantity: _i(m['quantity']),
        total: _d(m['total']),
      );
    }).toList();

    return StatisticsSummary(
      salesTotal: _d(map['sales_total']),
      salesDiscounts: _d(map['sales_discounts']),
      collectedTotal: _d(map['collected_total']),
      salesInvoiceCount: _i(map['sales_invoice_count']),
      purchasesTotal: _d(map['purchases_total']),
      purchaseInvoiceCount: _i(map['purchase_invoice_count']),
      returnsTotal: _d(map['returns_total']),
      returnCount: _i(map['return_count']),
      netSales: _d(map['net_sales']),
      expensesTotal: _d(map['expenses_total']),
      productCount: _i(map['product_count']),
      lowStockCount: _i(map['low_stock_count']),
      costOfGoodsSold: _d(map['cost_of_goods_sold']),
      returnedCost: _d(map['returned_cost']),
      grossProfit: _d(map['gross_profit']),
      netProfit: _d(map['net_profit']),
      dailySales: days,
      topProducts: top,
      linesWithoutCost: _i(map['sales_lines_with_zero_cost']),
    );
  }
}