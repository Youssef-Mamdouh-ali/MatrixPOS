import 'package:flutter/material.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../expenses/expense_strings.dart';
import '../../security/security_strings.dart';

class AppSidebar extends StatelessWidget {
  static const int settingsIndex = 6;

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onSecretOpen;
  final VoidCallback onLock;
  final bool compact;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.onSecretOpen,
    required this.onLock,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 76 : 250,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          left: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(-5, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 25),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(AppStrings.navOperations),
                  const SizedBox(height: 8),
                  _buildNavigationItem(
                    index: 0,
                    icon: Icons.point_of_sale_outlined,
                    selectedIcon: Icons.point_of_sale,
                    title: AppStrings.navSales,
                  ),
                  _buildNavigationItem(
                    index: 1,
                    icon: Icons.shopping_bag_outlined,
                    selectedIcon: Icons.shopping_bag,
                    title: AppStrings.navPurchases,
                  ),
                  _buildNavigationItem(
                    index: 2,
                    icon: Icons.assignment_return_outlined,
                    selectedIcon: Icons.assignment_return,
                    title: AppStrings.navSalesReturns,
                  ),
                  const SizedBox(height: 28),
                  _buildSectionTitle(AppStrings.navManagement),
                  const SizedBox(height: 8),
                  _buildNavigationItem(
                    index: 3,
                    icon: Icons.inventory_2_outlined,
                    selectedIcon: Icons.inventory_2,
                    title: AppStrings.navProducts,
                  ),
                  _buildNavigationItem(
                    index: 4,
                    icon: Icons.category_outlined,
                    selectedIcon: Icons.category,
                    title: AppStrings.navCategories,
                  ),
                  _buildNavigationItem(
                    index: 7,
                    icon: Icons.money_off_outlined,
                    selectedIcon: Icons.money_off,
                    title: ExpenseStrings.title,
                  ),
                ],
              ),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onSecretOpen,
      child: _buildLogo(),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: compact
          ? const EdgeInsets.fromLTRB(16, 20, 16, 0)
          : const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Row(
        mainAxisAlignment: compact
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.textOnPrimary,
              size: 24,
            ),
          ),
          if (!compact) const SizedBox(width: 12),
          if (!compact) const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MATRIX',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'POS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHint,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    if (compact) return const Divider(height: 1, color: AppColors.border);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textHint,
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String title,
  }) {
    final bool isSelected = selectedIndex == index;

    if (compact) {
      return _buildCompactItem(
        icon: isSelected ? selectedIcon : icon,
        title: title,
        selected: isSelected,
        onTap: () => onSelect(index),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onSelect(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 4,
                  height: isSelected ? 26 : 0,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                SizedBox(width: isSelected ? 10 : 14),
                Icon(
                  isSelected ? selectedIcon : icon,
                  size: 21,
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: isSelected ? 1 : 0,
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactItem({
    required IconData icon,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Tooltip(
        message: title,
        child: Material(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: Icon(
                icon,
                size: 22,
                color:
                    selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    final bool isSettingsSelected = selectedIndex == settingsIndex;

    if (compact) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
        child: Column(
          children: [
            _buildCompactItem(
              icon: Icons.settings_outlined,
              title: AppStrings.navSettings,
              selected: isSettingsSelected,
              onTap: () => onSelect(settingsIndex),
            ),
            _buildCompactItem(
              icon: Icons.lock_outline_rounded,
              title: SecurityStrings.lockNow,
              selected: false,
              onTap: onLock,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
      child: Column(
        children: [
          const Divider(
            color: AppColors.border,
            height: 1,
          ),
          const SizedBox(height: 10),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelect(settingsIndex),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isSettingsSelected
                      ? AppColors.primary.withValues(alpha: 0.10)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSettingsSelected
                          ? Icons.settings_rounded
                          : Icons.settings_outlined,
                      size: 21,
                      color: isSettingsSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.navSettings,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSettingsSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSettingsSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isSettingsSelected ? 1 : 0,
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onLock,
            icon: const Icon(Icons.lock_outline_rounded, size: 18),
            label: const Text(SecurityStrings.lockNow),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
          ),
          Text(
            'MatrixPOS v${AppInfo.version}',
            style: const TextStyle(fontSize: 10, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}
