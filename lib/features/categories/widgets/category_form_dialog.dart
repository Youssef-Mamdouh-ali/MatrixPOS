import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/features/categories/cubit/categories_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/category.dart';
import '../../../core/utils/bidi_text.dart';
import '../cubit/categories_cubit.dart';

Future<void> showCategoryFormDialog(
  BuildContext context, {
  Category? category,
}) async {
  final categoriesCubit = context.read<CategoriesCubit>();

  await showDialog(
    context: context,
    builder: (_) {
      return BlocProvider.value(
        value: categoriesCubit,
        child: CategoryFormDialog(
          category: category,
        ),
      );
    },
  );
}

class CategoryFormDialog extends StatefulWidget {
  final Category? category;

  const CategoryFormDialog({
    super.key,
    this.category,
  });

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  late final TextEditingController _nameController;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isSaving = false;

  bool get isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: BidiText.prepare(widget.category?.name ?? ''),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = BidiText.clean(_nameController.text).trim();

    final category = Category(
      id: widget.category?.id,
      name: name,
      createdAt: widget.category?.createdAt ?? DateTime.now(),
    );

    setState(() {
      _isSaving = true;
    });

    final success = await context.read<CategoriesCubit>().saveCategory(
          category,
        );

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.pop(context);
    } else {
      final state = context.read<CategoriesCubit>().state;

      if (state is CategoriesError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        isEditing ? AppStrings.categoryFormEdit : AppStrings.categoriesAdd,
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _nameController,
            autofocus: true,
            inputFormatters: [BidiText()],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!_isSaving) {
                _save();
              }
            },
            decoration: InputDecoration(
              labelText: AppStrings.categoryFormName,
              hintText: AppStrings.categoryFormHint,
              prefixIcon: const Icon(
                Icons.category_outlined,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (value) {
              final text = BidiText.clean(value ?? '').trim();

              if (text.isEmpty) {
                return AppStrings.categoryFormNameRequired;
              }

              if (text.length < 2) {
                return AppStrings.categoryFormNameShort;
              }

              return null;
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () {
                  Navigator.pop(context);
                },
          child: const Text(
            AppStrings.cancel,
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
          ),
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textOnPrimary,
                  ),
                )
              : Text(
                  isEditing ? AppStrings.categoryFormSaveEdit : AppStrings.add,
                ),
        ),
      ],
    );
  }
}
