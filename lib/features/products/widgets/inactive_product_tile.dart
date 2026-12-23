import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_icon_badge.dart';
import 'package:flutter/material.dart';

import '../../../data/models/product.dart';

class InactiveProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onRestore;

  const InactiveProductTile({
    super.key,
    required this.product,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const AppIconBadge(
            icon: Icons.inventory_2_outlined,
            size: 44,
            iconSize: 22,
            background: AppColors.surfaceMuted,
            color: AppColors.textSecondary,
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
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  product.barcode.isEmpty
                      ? AppStrings.inactiveNoBarcode
                      : AppStrings.barcodeLabel(product.barcode),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.price.toStringAsFixed(2)} ${AppStrings.currency}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.quantityLabel(product.quantity),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          OutlinedButton.icon(
            onPressed: onRestore,
            icon: const Icon(Icons.restore_rounded, size: 18),
            label: const Text(AppStrings.restore),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.4),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}