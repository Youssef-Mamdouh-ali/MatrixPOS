import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/core/widgets/confirm_dialog.dart';
import 'package:MatrixPOS/features/invoices/cubit/invoices_cubit.dart';
import 'package:MatrixPOS/services/printing/printer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/invoice.dart';
import '../../transactions/transaction_strings.dart';
import '../../transactions/widgets/line_item_tile.dart';
import '../../transactions/widgets/product_entry_area.dart';
import '../../transactions/widgets/saved_dialog.dart';
import '../../transactions/widgets/summary_panel.dart';
import '../../transactions/widgets/transaction_scaffold.dart';
import '../cubit/pos_cubit.dart';
import '../cubit/pos_state.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _barcodeFocus = FocusNode();

  @override
  void dispose() {
    _barcodeFocus.dispose();
    super.dispose();
  }

  Future<void> _onCheckout() async {
    final invoice = await context.read<PosCubit>().checkout();

    if (!mounted) return;

    if (invoice == null) {
      _barcodeFocus.requestFocus();
      return;
    }

    await context.read<InvoicesCubit>().refreshInvoices();

    if (!mounted) return;

    await showSavedDialog(
      context,
      title: AppStrings.posSaleDone,
      message: AppStrings.posInvoiceSaved,
      numberLabel: AppStrings.invoiceNumberLabel(invoice.invoiceNumber),
      newLabel: AppStrings.posNewSale,
      onPrint: () => _print(invoice),
    );

    if (mounted) _barcodeFocus.requestFocus();
  }

  Future<void> _print(Invoice invoice) async {
    await PrinterService.instance.generateAndPrintInvoice(invoice);
  }

  Future<void> _reprintLast() async {
    final invoice = context.read<PosCubit>().lastInvoice;
    if (invoice == null) return;

    try {
      await _print(invoice);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.printError(e)),
          backgroundColor: AppColors.danger,
        ),
      );
    }

    if (mounted) _barcodeFocus.requestFocus();
  }

  Future<void> _clear() async {
    final cubit = context.read<PosCubit>();

    final confirmed = await showConfirmDialog(
      context,
      title: TransactionStrings.clearTitle,
      message: TransactionStrings.clearMessage,
      confirmLabel: AppStrings.clear,
    );
    if (confirmed) cubit.clearCart();
    if (mounted) _barcodeFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PosCubit>();

    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        final loaded =
            state is PosLoaded ? state : const PosLoaded(cartItems: []);
        final items = loaded.cartItems;
        final canSave = !loaded.isCartEmpty && !loaded.isProcessing;

        return TransactionScaffold(
          icon: Icons.point_of_sale_rounded,
          title: TransactionStrings.salesTitle,
          subtitle: TransactionStrings.salesSubtitle,
          onSave: _onCheckout,
          actions: [
            if (cubit.lastInvoice != null)
              OutlinedButton.icon(
                onPressed: _reprintLast,
                icon: const Icon(Icons.print_outlined),
                label: const Text(TransactionStrings.printLast),
              ),
          ],
          items: ProductEntryArea(
            focusNode: _barcodeFocus,
            errorMessage: loaded.errorMessage,
            onProduct: (product) =>
                cubit.handleBarcodeScanned(product.barcode),
            onUnknownCode: cubit.handleBarcodeScanned,
            child: items.isEmpty
                ? const AppEmptyState(
                    icon: Icons.shopping_cart_outlined,
                    title: TransactionStrings.emptyTitle,
                    message: TransactionStrings.emptyMessage,
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final item = items[index];

                      return LineItemTile(
                        key: ValueKey(item.productId),
                        name: item.productName,
                        unitPrice: item.unitPrice,
                        quantity: item.quantity,
                        total: item.subtotal,
                        returnFocus: _barcodeFocus,
                        onQuantity: (q) => cubit.setQuantity(index, q),
                        onIncrement: () => cubit.incrementItem(index),
                        onDecrement: () =>
                            cubit.updateQuantity(index, item.quantity - 1),
                        onRemove: () => cubit.removeItem(index),
                      );
                    },
                  ),
          ),
          summary: SummaryPanel(
            total: loaded.total,
            actionLabel: AppStrings.posCheckout,
            actionIcon: Icons.point_of_sale_rounded,
            onAction: canSave ? _onCheckout : null,
            onClear: canSave ? _clear : null,
            children: [
              SummaryRow(TransactionStrings.itemsCount, '${items.length}'),
              SummaryRow(
                TransactionStrings.unitsCount,
                '${loaded.totalQuantity}',
              ),
            ],
          ),
        );
      },
    );
  }
}
