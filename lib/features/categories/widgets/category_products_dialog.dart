import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_error_view.dart' show AppErrorView;
import 'package:MatrixPOS/core/widgets/app_icon_badge.dart';
import 'package:MatrixPOS/core/widgets/app_search_field.dart';
import 'package:MatrixPOS/data/repositories/product_repository.dart';
import 'package:MatrixPOS/features/categories/widgets/category_product_tile.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../data/models/category.dart';
import '../../../data/models/product.dart';
import '../../products/widgets/product_form_dialog.dart';
import 'category_stat_card.dart';
import '../../../core/di/injection.dart';

Future<void> showCategoryProductsDialog(
  BuildContext context,
  Category category,
) {
  return showDialog(
    context: context,
    barrierColor: AppColors.barrier,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 70, vertical: 40),
      child: CategoryProductsDialog(category: category),
    ),
  );
}

class CategoryProductsDialog extends StatefulWidget {
  final Category category;

  const CategoryProductsDialog({
    super.key,
    required this.category,
  });

  @override
  State<CategoryProductsDialog> createState() => _CategoryProductsDialogState();
}

class _CategoryProductsDialogState extends State<CategoryProductsDialog> {
  final ProductRepository _repository = getIt<ProductRepository>();

  String _query = '';
  bool _loading = true;
  String? _error;
  List<Product> _products = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await _repository.getByCategory(widget.category.id!);

    if (!mounted) return;

    setState(() {
      _loading = false;
      _products = result.dataOrNull ?? const [];
      _error = result.errorOrNull;
    });
  }

  List<Product> get _filtered {
    if (_query.isEmpty) return _products;

    return _products.where((p) {
      return p.name.toLowerCase().contains(_query) ||
          p.barcode.toLowerCase().contains(_query);
    }).toList();
  }

  Future<void> _edit(Product product) async {
    await showProductFormDialog(context, product: product);

    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 950, maxHeight: 650),
      decoration: BoxDecoration(
        color: AppColors.scaffold,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowStrong,
            blurRadius: 40,
            offset: Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          _Header(name: widget.category.name),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: AppSearchField(
              onChanged: (value) {
                setState(() => _query = value.trim().toLowerCase());
              },
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return AppErrorView(message: _error!, onRetry: _load);
    }

    final filtered = _filtered;
    final isSearching = _query.isNotEmpty;

    if (filtered.isEmpty) {
      return isSearching
          ? AppEmptyState(
              icon: Icons.search_off_rounded,
              title: AppStrings.categoryProductsNoResults,
              message: AppStrings.categoryProductsNoMatch(_query),
            )
          : const AppEmptyState(
              icon: Icons.inventory_2_outlined,
              title: AppStrings.categoryProductsEmptyTitle,
              message: AppStrings.categoryProductsEmptyHint,
            );
    }

    final totalQuantity = filtered.fold<int>(0, (s, p) => s + p.quantity);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(
            children: [
              CategoryStatCard(
                icon: Icons.inventory_2_outlined,
                title: isSearching
                    ? AppStrings.categoryProductsSearchResults
                    : AppStrings.navProducts,
                value: '${filtered.length}',
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              CategoryStatCard(
                icon: Icons.layers_outlined,
                title: AppStrings.categoryProductsTotalQty,
                value: '$totalQuantity',
                color: AppColors.info,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = filtered[index];

              return CategoryProductTile(
                product: product,
                onTap: () => _edit(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final String name;

  const _Header({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          AppIconBadge(
            icon: Icons.category_rounded,
            size: 50,
            iconSize: 26,
            background: AppColors.primary.withValues(alpha: 0.1),
            color: AppColors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  AppStrings.categoryProductsSubtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: AppStrings.close,
            onPressed: () => Navigator.pop(context),
            style:
                IconButton.styleFrom(backgroundColor: AppColors.surfaceMuted),
            icon: const Icon(Icons.close_rounded, size: 21),
          ),
        ],
      ),
    );
  }
}
