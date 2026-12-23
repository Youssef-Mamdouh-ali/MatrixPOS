import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/core/widgets/app_error_view.dart';
import 'package:MatrixPOS/core/widgets/min_height.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';
import '../widgets/categories_header.dart';
import '../widgets/categories_list.dart';
import '../widgets/category_form_dialog.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryFormDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          AppStrings.categoriesAdd,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: MinHeight(
          height: 460,
          child: Padding(
          padding: const EdgeInsets.all(24),
          child: BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, state) {
              if (state is CategoriesLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is CategoriesError) {
                return AppErrorView(
                  message: state.message,
                  onRetry: () =>
                      context.read<CategoriesCubit>().loadCategories(),
                );
              }

              if (state is! CategoriesLoaded) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CategoriesHeader(count: state.categories.length),
                  const SizedBox(height: 20),
                  Expanded(
                    child: state.categories.isEmpty
                        ? AppEmptyState(
                            icon: Icons.category_outlined,
                            title: AppStrings.categoriesEmptyTitle,
                            message: AppStrings.categoriesEmptyHint,
                            action: ElevatedButton.icon(
                              onPressed: () => showCategoryFormDialog(context),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text(AppStrings.categoriesAdd),
                            ),
                          )
                        : CategoriesList(categories: state.categories),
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
