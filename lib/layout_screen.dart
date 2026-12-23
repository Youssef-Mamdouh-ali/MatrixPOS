import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'features/admin/admin_screen.dart';
import 'features/categories/views/categories_screen.dart';
import 'features/expenses/views/expenses_screen.dart';
import 'features/layout/widgets/app_sidebar.dart';
import 'features/pos/views/pos_screen.dart';
import 'features/products/views/products_screen.dart';
import 'features/purchases/views/purchases_screen.dart';
import 'features/sales_returns/views/sales_return_screen.dart';
import 'features/security/pin_dialog.dart';
import 'features/settings/view/settings_screen.dart';

class LayoutScreen extends StatefulWidget {
  final VoidCallback onLock;

  const LayoutScreen({super.key, required this.onLock});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  static const int _adminIndex = 5;

  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    PosScreen(),
    PurchaseScreen(),
    SalesReturnsScreen(),
    ProductsScreen(),
    CategoriesScreen(),
    AdminScreen(),
    SettingsScreen(),
    ExpensesScreen(),
  ];

  void _changeScreen(int index) {
    if (index < 0 || index >= _screens.length) return;
    setState(() => _selectedIndex = index);
  }

  Future<void> _openAdmin() async {
    final allowed = await requestStatsAccess(context);
    if (allowed && mounted) _changeScreen(_adminIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: Row(
          children: [
            AppSidebar(
              compact: MediaQuery.sizeOf(context).width < 1100,
              selectedIndex: _selectedIndex,
              onSelect: _changeScreen,
              onSecretOpen: _openAdmin,
              onLock: widget.onLock,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: KeyedSubtree(
                  key: ValueKey(_selectedIndex),
                  child: _screens[_selectedIndex],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
