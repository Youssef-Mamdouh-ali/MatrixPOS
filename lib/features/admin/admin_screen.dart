import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../invoices/views/invoices_screen.dart';
import '../statistics/statistics_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: AppColors.surface,
            child: TabBar(
              tabs: [
                Tab(
                  icon: Icon(Icons.analytics_outlined),
                  text: AppStrings.navStatistics,
                ),
                Tab(
                  icon: Icon(Icons.receipt_long_outlined),
                  text: AppStrings.navInvoices,
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                StatisticsScreen(),
                InvoicesScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
