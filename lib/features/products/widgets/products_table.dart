import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/confirm_dialog.dart';
import 'package:MatrixPOS/features/categories/cubit/categories_cubit.dart';
import 'package:MatrixPOS/features/categories/cubit/categories_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product.dart';
import '../cubit/products_cubit.dart';
import 'product_form_dialog.dart';
import 'product_row.dart';
import 'product_table_header.dart';

class ProductsTable extends StatelessWidget {
  final List<Product> products;

  const ProductsTable({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, categoriesState) {
        final categoryNames = <int, String>{
          if (categoriesState is CategoriesLoaded)
            for (final category in categoriesState.categories)
              if (category.id != null) category.id!: category.name,
        };

        final table = Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ProductTableHeader(),
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: products.length,
                  separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return ProductRow(
                      product: product,
                      categoryName: categoryNames[product.categoryId] ??
                          AppStrings.noCategory,
                      onEdit: () =>
                          showProductFormDialog(context, product: product),
                      onDelete: () => _confirmDelete(context, product),
                    );
                  },
                ),
              ),
            ],
          ),
        );

        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: constraints.maxWidth < 760 ? 760 : constraints.maxWidth,
              child: table,
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.confirmDelete,
      message: AppStrings.productDeleteConfirm(product.name),
      confirmLabel: AppStrings.delete,
    );

    if (confirmed && context.mounted) {
      await context.read<ProductsCubit>().deleteProduct(product.id!);
    }
  }
}