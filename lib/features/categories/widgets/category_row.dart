import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/utils/formatters.dart';
import 'package:MatrixPOS/core/widgets/app_icon_badge.dart';
import 'package:MatrixPOS/core/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/category.dart';
import '../cubit/categories_cubit.dart';
import 'category_form_dialog.dart';
import 'category_products_dialog.dart';

class CategoryRow extends StatelessWidget {
  final Category category;

  const CategoryRow({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showCategoryProductsDialog(context, category),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              AppIconBadge(
                icon: Icons.category_outlined,
                size: 44,
                iconSize: 22,
                background: AppColors.primary.withValues(alpha: 0.1),
                color: AppColors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      AppStrings.categoriesTapToView,
                      style: TextStyle(fontSize: 11, color: AppColors.textHint),
                    ),
                  ],
                ),
              ),
              if (category.createdAt != null)
                Text(
                  Formatters.date(category.createdAt!),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              const SizedBox(width: 12),
              const Icon(
                Icons.chevron_left_rounded,
                size: 22,
                color: AppColors.textHint,
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: AppStrings.edit,
                onPressed: () =>
                    showCategoryFormDialog(context, category: category),
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              IconButton(
                tooltip: AppStrings.delete,
                color: AppColors.danger,
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.categoriesDeleteTitle,
      message: AppStrings.categoriesDeleteConfirm(category.name),
      confirmLabel: AppStrings.delete,
    );

    if (confirmed && context.mounted) {
      await context.read<CategoriesCubit>().deleteCategory(category.id!);
    }
  }
}
