import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/core/widgets/app_error_view.dart';
import 'package:MatrixPOS/core/widgets/min_height.dart';
import 'package:MatrixPOS/core/widgets/app_search_field.dart';
import 'package:MatrixPOS/features/products/widgets/products_header.dart';
import 'package:MatrixPOS/features/products/widgets/products_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import '../cubit/products_state.dart';
import '../widgets/product_form_dialog.dart';


class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _lowStockOnly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProductFormDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          AppStrings.productsAdd,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: MinHeight(
          height: 520,
          child: Padding(
          padding: const EdgeInsets.all(24),
          child: BlocBuilder<ProductsCubit, ProductsState>(
            builder: (context, state) {
              if (state is ProductsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ProductsError) {
                return AppErrorView(
                  message: state.message,
                  onRetry: () => context.read<ProductsCubit>().loadProducts(),
                );
              }

              if (state is! ProductsLoaded) {
                return const SizedBox.shrink();
              }

              final lowStock = state.products
                  .where((p) => p.quantity <= p.minQuantityAlert)
                  .toList();
              final products = _lowStockOnly ? lowStock : state.products;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProductsHeader(
                    count: products.length,
                    lowStockCount: lowStock.length,
                    lowStockOnly: _lowStockOnly,
                    onToggleLowStock: () =>
                        setState(() => _lowStockOnly = !_lowStockOnly),
                  ),
                  const SizedBox(height: 20),
                  AppSearchField(
                    initialText: state.searchQuery,
                    onChanged: (query) =>
                        context.read<ProductsCubit>().search(query),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _lowStockOnly && products.isEmpty
                        ? const AppEmptyState(
                            icon: Icons.check_circle_outline_rounded,
                            title: 'لا توجد نواقص',
                            message: 'كل المنتجات فوق حد التنبيه',
                          )
                        : products.isEmpty
                        ? _EmptyProducts(
                      hasSearch: state.searchQuery.trim().isNotEmpty,
                    )
                        : ProductsTable(products: products),
                  ),
                ],
              );
            },
          ),
        ),
        ),
      ),
    );
  }
}

class _EmptyProducts extends StatelessWidget {
  final bool hasSearch;

  const _EmptyProducts({required this.hasSearch});

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: hasSearch ? Icons.search_off_rounded : Icons.inventory_2_outlined,
      title: hasSearch
          ? AppStrings.productsNoMatchTitle
          : AppStrings.productsEmptyTitle,
      message: hasSearch
          ? AppStrings.productsNoMatchHint
          : AppStrings.productsEmptyHint,
      action: hasSearch
          ? null
          : ElevatedButton.icon(
        onPressed: () => showProductFormDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.productsAdd),
      ),
    );
  }
}