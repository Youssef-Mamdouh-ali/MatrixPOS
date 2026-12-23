import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/utils/formatters.dart';
import 'package:MatrixPOS/core/widgets/app_icon_badge.dart';
import 'package:flutter/material.dart';

import '../../../data/models/product.dart';

class CategoryProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const CategoryProductTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.quantity <= product.minQuantityAlert;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              AppIconBadge(
                icon: Icons.inventory_2_outlined,
                size: 44,
                iconSize: 22,
                background: AppColors.primary.withValues(alpha: 0.08),
                color: AppColors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      AppStrings.categoryProductBarcode(product.barcode),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StockBadge(quantity: product.quantity, isLow: isLowStock),
              const SizedBox(width: 20),
              SizedBox(
                width: 100,
                child: Text(
                  Formatters.currency(product.price),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  final int quantity;
  final bool isLow;

  const _StockBadge({required this.quantity, required this.isLow});

  @override
  Widget build(BuildContext context) {
    final color = isLow ? AppColors.warning : AppColors.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        AppStrings.categoryProductPieces(quantity),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}