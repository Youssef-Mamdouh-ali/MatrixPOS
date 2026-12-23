import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/utils/formatters.dart';
import 'package:flutter/material.dart';

import '../../../data/models/statistics_summary.dart';

class SalesChart extends StatelessWidget {
  final List<DailySales> allDays;

  const SalesChart({super.key, required this.allDays});

  static const int _maxDays = 14;

  @override
  Widget build(BuildContext context) {
    final days = allDays.length > _maxDays
        ? allDays.sublist(allDays.length - _maxDays)
        : allDays;

    final maxValue = days.fold<double>(
      0,
          (max, d) => d.total.abs() > max ? d.total.abs() : max,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.statsChartTitle,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            AppStrings.statsChartHint,
            style: TextStyle(fontSize: 12, color: AppColors.textHint),
          ),
          const SizedBox(height: 22),
          if (days.isEmpty)
            const SizedBox(
              height: 100,
              child: Center(child: Text(AppStrings.statsChartEmpty)),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days) _Bar(day: day, maxValue: maxValue),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final DailySales day;
  final double maxValue;

  const _Bar({required this.day, required this.maxValue});

  @override
  Widget build(BuildContext context) {
    final height = maxValue <= 0
        ? 4.0
        : (day.total.abs() / maxValue * 105).clamp(4.0, 105.0).toDouble();

    final parts = day.day.split('-');
    final label = parts.length == 3 ? '${parts[2]}/${parts[1]}' : day.day;

    return Container(
      width: 54,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 32,
            child: FittedBox(
              child: Text(
                Formatters.number(day.total),
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: height,
            decoration: BoxDecoration(
              color: day.total < 0 ? AppColors.chartRose : AppColors.primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(7),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}