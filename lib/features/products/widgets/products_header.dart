import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/count_chip.dart';
import 'package:MatrixPOS/core/widgets/page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import 'inactive_products_dialog.dart';

class ProductsHeader extends StatelessWidget {
  final int count;

  final int lowStockCount;
  final bool lowStockOnly;
  final VoidCallback onToggleLowStock;

  const ProductsHeader({
    super.key,
    required this.count,
    required this.lowStockCount,
    required this.lowStockOnly,
    required this.onToggleLowStock,
  });

  @override
  Widget build(BuildContext context) {
    return PageHeader(
      icon: Icons.inventory_2_rounded,
      title: AppStrings.productsTitle,
      subtitle: AppStrings.productsSubtitle,
      actions: [
        Badge(
          isLabelVisible: lowStockCount > 0,
          label: Text('$lowStockCount'),
          backgroundColor: AppColors.danger,
          child: Container(
            decoration: BoxDecoration(
              color: lowStockOnly ? AppColors.dangerLight : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: lowStockOnly ? AppColors.danger : AppColors.border,
              ),
            ),
            child: IconButton(
              tooltip: lowStockOnly ? 'عرض كل المنتجات' : 'المنتجات الناقصة',
              onPressed: onToggleLowStock,
              icon: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.danger,
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            tooltip: AppStrings.productsInactiveTooltip,
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => InactiveProductsDialog(
                  productsCubit: context.read<ProductsCubit>(),
                ),
              );
            },
            icon: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.primary,
            ),
          ),
        ),
        CountChip(
          icon: Icons.inventory_2_outlined,
          count: count,
          label: AppStrings.productsUnit,
        ),
      ],
    );
  }
}