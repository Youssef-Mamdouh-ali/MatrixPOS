import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/product.dart';
import '../cubit/product_search_cubit.dart';
import '../transaction_strings.dart';
import '../../../core/di/injection.dart';

class ProductEntryArea extends StatelessWidget {
  final FocusNode focusNode;
  final ValueChanged<Product> onProduct;

  final ValueChanged<String> onUnknownCode;
  final String? errorMessage;

  final bool showCost;
  final Widget child;

  const ProductEntryArea({
    super.key,
    required this.focusNode,
    required this.onProduct,
    required this.onUnknownCode,
    required this.child,
    this.errorMessage,
    this.showCost = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductSearchCubit>(),
      child: _EntryBody(area: this),
    );
  }
}

class _EntryBody extends StatefulWidget {
  final ProductEntryArea area;

  const _EntryBody({required this.area});

  @override
  State<_EntryBody> createState() => _EntryBodyState();
}

class _EntryBodyState extends State<_EntryBody> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.area.focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    context.read<ProductSearchCubit>().search('');
    widget.area.focusNode.requestFocus();
  }

  void _select(Product product) {
    _clear();
    widget.area.onProduct(product);
  }

  Future<void> _submit(String value) async {
    final code = value.trim();
    if (code.isEmpty) return;

    final search = context.read<ProductSearchCubit>();
    final results = search.state.query == code
        ? search.state.results
        : const <Product>[];

    if (results.length > 1 && int.tryParse(code) == null) {
      widget.area.focusNode.requestFocus();
      return;
    }

    _clear();

    final found = await search.findByBarcode(code);
    if (!mounted) return;

    final product =
        found.dataOrNull ?? (results.length == 1 ? results.first : null);

    if (product != null) {
      widget.area.onProduct(product);
    } else {
      widget.area.onUnknownCode(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.area.errorMessage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          focusNode: widget.area.focusNode,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: TransactionStrings.entryHint,
            prefixIcon: const Icon(
              Icons.qr_code_scanner_rounded,
              color: AppColors.primaryDark,
            ),
            suffixIcon: IconButton(
              onPressed: () => _submit(_controller.text),
              icon: const Icon(Icons.keyboard_return_rounded),
            ),
          ),
          onChanged: (value) =>
              context.read<ProductSearchCubit>().search(value),
          onEditingComplete: () {},
          onSubmitted: _submit,
          onTapOutside: (_) {},
        ),
        if (error != null) ...[
          const SizedBox(height: 10),
          _ErrorBanner(message: error),
        ],
        const SizedBox(height: 12),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: widget.area.child),
              Positioned.fill(child: _buildResults()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    return BlocBuilder<ProductSearchCubit, ProductSearchState>(
      builder: (context, state) {
        if (state.query.isEmpty || state.isLoading) {
          return const SizedBox.shrink();
        }

        return Align(
          alignment: Alignment.topCenter,
          child: Material(
            color: AppColors.surface,
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: state.results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      state.errorMessage ?? TransactionStrings.noResults,
                      style: AppTextStyles.subtitle,
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final product = state.results[index];
                      final price = widget.area.showCost
                          ? product.costPrice
                          : product.price;

                      return ListTile(
                        onTap: () => _select(product),
                        title: Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${product.barcode}  •  ${product.quantity}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(
                          Formatters.currency(price),
                          style: AppTextStyles.price,
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.dangerBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.errorText,
            ),
          ),
        ],
      ),
    );
  }
}
