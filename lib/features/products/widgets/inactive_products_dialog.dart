import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_error_view.dart';
import 'package:MatrixPOS/core/widgets/app_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product.dart';
import '../cubit/inactiveProductsCubit/inactive_products_cubit.dart';
import '../cubit/products_cubit.dart';
import 'inactive_product_tile.dart';
import '../../../core/di/injection.dart';

class InactiveProductsDialog extends StatelessWidget {
  final ProductsCubit productsCubit;

  const InactiveProductsDialog({super.key, required this.productsCubit});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InactiveProductsCubit>(),
      child: _Content(productsCubit: productsCubit),
    );
  }
}

class _Content extends StatelessWidget {
  final ProductsCubit productsCubit;

  const _Content({required this.productsCubit});

  Future<void> _restore(BuildContext context, Product product) async {
    if (product.id == null) return;

    final restored =
    await context.read<InactiveProductsCubit>().restoreProduct(product.id!);

    if (!context.mounted || !restored) return;

    await productsCubit.loadProducts();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.inactiveRestored(product.name))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 650),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const _Header(),
              const SizedBox(height: 20),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 16),
              Expanded(
                child:
                BlocBuilder<InactiveProductsCubit, InactiveProductsState>(
                  builder: (context, state) {
                    if (state is InactiveProductsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is InactiveProductsError) {
                      return AppErrorView(
                        message: state.message,
                        onRetry: () => context
                            .read<InactiveProductsCubit>()
                            .loadInactiveProducts(),
                      );
                    }

                    if (state is InactiveProductsLoaded) {
                      if (state.products.isEmpty) return const _Empty();

                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: state.products.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: AppColors.border,
                          ),
                          itemBuilder: (context, index) {
                            final product = state.products[index];

                            return InactiveProductTile(
                              product: product,
                              onRestore: () => _restore(context, product),
                            );
                          },
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconBadge(
          icon: Icons.inventory_2_outlined,
          size: 48,
          iconSize: 25,
          background: AppColors.primary.withValues(alpha: 0.1),
          color: AppColors.primary,
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.inactiveTitle,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                AppStrings.inactiveSubtitle,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: AppStrings.close,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 60, color: AppColors.textHint),
          SizedBox(height: 16),
          Text(
            AppStrings.inactiveEmptyTitle,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            AppStrings.inactiveEmptyHint,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}