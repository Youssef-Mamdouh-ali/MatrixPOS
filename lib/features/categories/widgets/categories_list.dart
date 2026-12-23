import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../data/models/category.dart';
import 'category_row.dart';

class CategoriesList extends StatelessWidget {
  final List<Category> categories;

  const CategoriesList({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: categories.length,
        separatorBuilder: (_, __) =>
        const Divider(height: 1, color: AppColors.divider),
        itemBuilder: (context, index) =>
            CategoryRow(category: categories[index]),
      ),
    );
  }
}