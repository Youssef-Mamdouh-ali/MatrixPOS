import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/widgets/app_form_field.dart';
import 'package:MatrixPOS/core/widgets/app_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/bidi_text.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/category.dart';
import '../../../data/models/product.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../../categories/cubit/categories_state.dart';
import '../cubit/products_cubit.dart';

Future<void> showProductFormDialog(
  BuildContext context, {
  Product? product,
}) {
  return showDialog(
    context: context,
    builder: (_) => ProductFormDialog(
      product: product,
    ),
  );
}

class ProductFormDialog extends StatefulWidget {
  final Product? product;

  const ProductFormDialog({
    super.key,
    this.product,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _priceController;
  late final TextEditingController _costController;
  late final TextEditingController _quantityController;
  late final TextEditingController _minAlertController;

  final _formKey = GlobalKey<FormState>();

  int? _selectedCategoryId;

  Product? get _product => widget.product;

  bool get _isEditing => _product != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: BidiText.prepare(_product?.name ?? ''),
    );

    _barcodeController = TextEditingController(
      text: _product?.barcode ?? '',
    );

    _priceController = TextEditingController(
      text: _product?.price.toString() ?? '',
    );

    _costController = TextEditingController(
      text: _product?.costPrice.toString() ?? '0',
    );

    _quantityController = TextEditingController(
      text: _product?.quantity.toString() ?? '',
    );

    _minAlertController = TextEditingController(
      text: _product?.minQuantityAlert.toString() ?? '5',
    );

    _selectedCategoryId = _product?.categoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _quantityController.dispose();
    _minAlertController.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newProduct = Product(
      id: _product?.id,
      name: BidiText.clean(_nameController.text).trim(),
      barcode: _barcodeController.text.trim(),
      price: double.parse(_priceController.text),
      costPrice: double.tryParse(_costController.text) ?? 0,
      quantity: int.parse(_quantityController.text),
      categoryId: _selectedCategoryId,
      minQuantityAlert: int.tryParse(
            _minAlertController.text,
          ) ??
          5,
    );

    final cubit = context.read<ProductsCubit>();

    final error = await cubit.saveProduct(newProduct);

    if (!mounted) {
      return;
    }

    if (error == null) {
      Navigator.pop(context);
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.error_outline_rounded,
          color: AppColors.danger,
          size: 40,
        ),
        content: Text(error, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(
          24,
          24,
          24,
          10,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 10,
        ),
        title: Row(
          children: [
            AppIconBadge(
              icon: _isEditing ? Icons.edit_outlined : Icons.add_box_outlined,
              size: 44,
            ),
            const SizedBox(width: 12),
            Text(
              _isEditing
                  ? AppStrings.productFormEdit
                  : AppStrings.productFormNew,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 620,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const AppFormSectionTitle(
                    title: AppStrings.productFormData,
                    icon: Icons.inventory_2_outlined,
                  ),

                  const SizedBox(height: 14),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppFormField(
                          controller: _nameController,
                          label: AppStrings.productFormName,
                          icon: Icons.shopping_bag_outlined,
                          inputFormatters: [BidiText()],
                          validator: (value) => Validators.productName(
                            BidiText.clean(value ?? ''),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCategoryDropdown(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  AppFormField(
                    controller: _barcodeController,
                    label: AppStrings.barcode,
                    helperText: AppStrings.productFormBarcodeHelper,
                    icon: Icons.qr_code_scanner_rounded,
                    validator: Validators.barcode,
                  ),

                  const SizedBox(height: 24),

                  const AppFormSectionTitle(
                    title: AppStrings.productFormPricesStock,
                    icon: Icons.storefront_outlined,
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: AppFormField(
                          controller: _priceController,
                          label: AppStrings.productFormSellPrice,
                          icon: Icons.sell_outlined,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: Validators.price,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppFormField(
                          controller: _costController,
                          label: AppStrings.productFormCostPrice,
                          helperText: AppStrings.optional,
                          icon: Icons.shopping_cart_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: Validators.optionalNumber,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: AppFormField(
                          controller: _quantityController,
                          label: AppStrings.productFormAvailableQty,
                          icon: Icons.inventory_outlined,
                          keyboardType: const TextInputType.numberWithOptions(signed: true),                          validator: Validators.quantity,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppFormField(
                          controller: _minAlertController,
                          label: AppStrings.productFormMinAlert,
                          helperText: AppStrings.productFormMinAlertHelper,
                          icon: Icons.warning_amber_outlined,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          24,
          10,
          24,
          20,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
            child: const Text(AppStrings.cancel),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(
              Icons.check_rounded,
              size: 20,
            ),
            label: Text(
              _isEditing
                  ? AppStrings.saveChanges
                  : AppStrings.productFormSubmitNew,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state is CategoriesLoading) {
          return InputDecorator(
            decoration: InputDecoration(
              labelText: AppStrings.category,
              prefixIcon: const Icon(
                Icons.category_outlined,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const SizedBox(
              height: 24,
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
          );
        }

        if (state is CategoriesError) {
          return InputDecorator(
            decoration: InputDecoration(
              labelText: AppStrings.category,
              prefixIcon: const Icon(
                Icons.error_outline,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              state.message,
              style: const TextStyle(
                color: AppColors.danger,
                fontSize: 12,
              ),
            ),
          );
        }

        if (state is CategoriesLoaded) {
          final categories = state.categories;

          final selectedCategoryExists = categories.any(
            (category) => category.id == _selectedCategoryId,
          );

          if (!selectedCategoryExists) {
            _selectedCategoryId = null;
          }

          return DropdownButtonFormField<int>(
            initialValue: _selectedCategoryId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: AppStrings.category,
              prefixIcon: const Icon(
                Icons.category_outlined,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            hint: const Text(AppStrings.productFormChooseCategory),
            items: categories.map(
              (Category category) {
                return DropdownMenuItem<int>(
                  value: category.id,
                  child: Text(
                    category.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ).toList(),
            onChanged: categories.isEmpty
                ? null
                : (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
          );
        }

        return InputDecorator(
          decoration: InputDecoration(
            labelText: AppStrings.category,
            prefixIcon: const Icon(
              Icons.category_outlined,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(AppStrings.productFormNoCategories),
        );
      },
    );
  }
}
