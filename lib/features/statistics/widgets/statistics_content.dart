import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/theme/app_text_styles.dart';
import 'package:MatrixPOS/core/utils/formatters.dart';
import 'package:MatrixPOS/core/widgets/app_card.dart';
import 'package:flutter/material.dart';

import '../../../data/models/statistics_summary.dart';
import '../stats_strings.dart';
import 'sales_chart.dart';

class StatisticsContent extends StatelessWidget {
  final StatisticsSummary summary;

  const StatisticsContent({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final profitColor =
        s.netProfit >= 0 ? AppColors.success : AppColors.dangerStrong;
    final onCredit = s.salesTotal - s.collectedTotal;
    final average =
        s.salesInvoiceCount == 0 ? 0.0 : s.salesTotal / s.salesInvoiceCount;

    final tiles = [
      _Tile(
        title: AppStrings.statsNetProfit,
        value: Formatters.money(s.netProfit),
        note: s.netProfit >= 0
            ? AppStrings.statsNetProfitPositive
            : AppStrings.statsNetProfitNegative,
        icon: Icons.account_balance_wallet_outlined,
        color: profitColor,
        highlighted: true,
      ),
      _Tile(
        title: AppStrings.statsNetSales,
        value: Formatters.money(s.netSales),
        note: '${AppStrings.statsInvoices(s.salesInvoiceCount)} • '
            '${StatsStrings.invoicesAndAverage} ${Formatters.money(average)}',
        icon: Icons.point_of_sale_rounded,
        color: AppColors.chartTeal,
      ),
      _Tile(
        title: AppStrings.statsCollected,
        value: Formatters.money(s.collectedTotal),
        note: onCredit > 0.005
            ? '${StatsStrings.onCredit}: ${Formatters.money(onCredit)}'
            : StatsStrings.allCollected,
        icon: Icons.payments_outlined,
        color: AppColors.chartPurple,
      ),
      _Tile(
        title: StatsStrings.purchases,
        value: Formatters.money(s.purchasesTotal),
        note: AppStrings.statsPurchaseInvoices(s.purchaseInvoiceCount),
        icon: Icons.shopping_bag_outlined,
        color: AppColors.chartSlate,
      ),
    ];

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.dailySales.length > 1) ...[
          SalesChart(allDays: s.dailySales),
          const SizedBox(height: 12),
        ],
        _TopProducts(products: s.topProducts),
      ],
    );
    final side = _ProfitBreakdown(summary: s);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900 ? 4 : (width >= 480 ? 2 : 1);
        final tileWidth = (width - 12 * (columns - 1)) / columns;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final tile in tiles)
                  SizedBox(width: tileWidth, height: 128, child: tile),
              ],
            ),
            if (s.linesWithoutCost > 0) ...[
              const SizedBox(height: 12),
              _Warning(StatsStrings.missingCost(s.linesWithoutCost)),
            ],
            const SizedBox(height: 12),
            if (width >= 900)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: main),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: side),
                ],
              )
            else ...[
              side,
              const SizedBox(height: 12),
              main,
            ],
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final String title;
  final String value;
  final String note;
  final IconData icon;
  final Color color;
  final bool highlighted;

  const _Tile({
    required this.title,
    required this.value,
    required this.note,
    required this.icon,
    required this.color,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = highlighted ? AppColors.textOnPrimary : AppColors.textPrimary;
    final muted =
        highlighted ? AppColors.textOnPrimary : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? color : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: highlighted ? color : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
              ),
              Icon(icon, size: 20, color: highlighted ? text : color),
            ],
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: text,
                ),
              ),
            ),
          ),
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: muted),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _Line(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    final style = (bold ? AppTextStyles.bodyBold : AppTextStyles.body)
        .copyWith(color: color);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          const SizedBox(width: 8),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _ProfitBreakdown extends StatelessWidget {
  final StatisticsSummary summary;

  const _ProfitBreakdown({required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;

    return _Section(
      title: StatsStrings.howProfit,
      children: [
        _Line(StatsStrings.sales, Formatters.money(s.salesTotal)),
        _Line(StatsStrings.returns, Formatters.money(s.returnsTotal)),
        _Line(StatsStrings.netSales, Formatters.money(s.netSales), bold: true),
        const Divider(),
        _Line(
          StatsStrings.cost,
          Formatters.money(s.costOfGoodsSold - s.returnedCost),
        ),
        _Line(
          StatsStrings.grossProfit,
          Formatters.money(s.grossProfit),
          bold: true,
        ),
        const Divider(),
        _Line(StatsStrings.expenses, Formatters.money(s.expensesTotal)),
        _Line(
          StatsStrings.netProfit,
          Formatters.money(s.netProfit),
          bold: true,
          color: s.netProfit >= 0 ? AppColors.success : AppColors.dangerStrong,
        ),
      ],
    );
  }
}

class _TopProducts extends StatelessWidget {
  final List<TopProduct> products;

  const _TopProducts({required this.products});

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: StatsStrings.topProducts,
      children: [
        if (products.isEmpty)
          const Text(StatsStrings.noSales, style: AppTextStyles.subtitle),
        for (final product in products)
          _Line(
            '${product.name}  (${StatsStrings.pieces(product.quantity)})',
            Formatters.money(product.total),
          ),
      ],
    );
  }
}

class _Warning extends StatelessWidget {
  final String message;

  const _Warning(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.warningIcon),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
