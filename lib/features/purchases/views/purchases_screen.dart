import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/utils/formatters.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/core/widgets/confirm_dialog.dart';
import 'package:MatrixPOS/services/printing/printer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../transactions/transaction_strings.dart';
import '../../transactions/widgets/line_item_tile.dart';
import '../../transactions/widgets/product_entry_area.dart';
import '../../transactions/widgets/saved_dialog.dart';
import '../../transactions/widgets/summary_panel.dart';
import '../../transactions/widgets/transaction_scaffold.dart';
import '../cubit/purchases_cubit.dart';
import '../cubit/purchases_state.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _barcodeFocus = FocusNode();
  final _discountController = TextEditingController(text: '0');
  final _paidController = TextEditingController(text: '0');

  @override
  void dispose() {
    _barcodeFocus.dispose();
    _discountController.dispose();
    _paidController.dispose();
    super.dispose();
  }

  double get _discount => double.tryParse(_discountController.text) ?? 0;
  double get _paid => double.tryParse(_paidController.text) ?? 0;

  void _resetFields() {
    _discountController.text = '0';
    _paidController.text = '0';
  }

  Future<void> _save() async {
    final invoice = await context.read<PurchaseCubit>().savePurchaseInvoice(
          discount: _discount,
          paidAmount: _paid,
        );

    if (!mounted) return;
    if (invoice == null) {
      _barcodeFocus.requestFocus();
      return;
    }

    _resetFields();

    await showSavedDialog(
      context,
      title: AppStrings.purchasesSavedTitle,
      message: AppStrings.purchasesSavedMessage,
      numberLabel: AppStrings.invoiceNumberLabel(invoice.invoiceNumber),
      newLabel: AppStrings.purchasesNewInvoice,
      onPrint: () async {
        await PrinterService.instance.generateAndPrintPurchaseInvoice(invoice);
      },
    );

    if (mounted) _barcodeFocus.requestFocus();
  }

  Future<void> _clear() async {
    final cubit = context.read<PurchaseCubit>();

    final confirmed = await showConfirmDialog(
      context,
      title: TransactionStrings.clearTitle,
      message: TransactionStrings.clearMessage,
      confirmLabel: AppStrings.clear,
    );
    if (!mounted) return;
    if (confirmed) {
      cubit.clearCart();
      setState(_resetFields);
    }
    _barcodeFocus.requestFocus();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.danger),
      );
  }

  Widget _moneyField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: AppStrings.currency,
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => _barcodeFocus.requestFocus(),
      onTapOutside: (_) => _barcodeFocus.requestFocus(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PurchaseCubit>();

    return BlocConsumer<PurchaseCubit, PurchaseState>(
      listener: (context, state) {
        if (state is PurchaseError) _showError(state.message);
      },
      buildWhen: (_, current) => current is! PurchaseError,
      builder: (context, state) {
        final purchase = state is PurchaseLoaded ? state : PurchaseLoaded();
        final items = purchase.items;
        final total = purchase.subtotal - _discount;
        final remaining = total - _paid;
        final busy = state is PurchaseLoading;

        return TransactionScaffold(
          icon: Icons.shopping_bag_rounded,
          title: TransactionStrings.purchaseTitle,
          subtitle: TransactionStrings.purchaseSubtitle,
          onSave: _save,
          items: ProductEntryArea(
            focusNode: _barcodeFocus,
            showCost: true,
            onProduct: cubit.addProduct,
            onUnknownCode: (code) =>
                _showError(AppStrings.posBarcodeNotFound(code)),
            child: busy
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? const AppEmptyState(
                        icon: Icons.shopping_bag_outlined,
                        title: TransactionStrings.emptyTitle,
                        message: TransactionStrings.emptyMessage,
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final item = items[index];
                          final id = item.productId;

                          return LineItemTile(
                            key: ValueKey(id),
                            name: item.productName,
                            unitPrice: item.unitCost,
                            quantity: item.quantity,
                            total: item.subtotal,
                            returnFocus: _barcodeFocus,
                            onUnitPrice: (v) => cubit.updateUnitCost(id, v),
                            onQuantity: (q) {
                              cubit.updateQuantity(id, q);
                              return true;
                            },
                            onIncrement: () =>
                                cubit.updateQuantity(id, item.quantity + 1),
                            onDecrement: () =>
                                cubit.updateQuantity(id, item.quantity - 1),
                            onRemove: () => cubit.removeProduct(id),
                          );
                        },
                      ),
          ),
          summary: SummaryPanel(
            total: total,
            actionLabel: AppStrings.purchasesSave,
            actionIcon: Icons.save_rounded,
            onAction: items.isEmpty ? null : _save,
            onClear: items.isEmpty ? null : _clear,
            children: [
              _moneyField(_discountController, AppStrings.discount),
              const SizedBox(height: 12),
              _moneyField(_paidController, AppStrings.paid),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: items.isEmpty
                      ? null
                      : () => setState(
                            () => _paidController.text =
                                total.toStringAsFixed(2),
                          ),
                  child: const Text(TransactionStrings.payFull),
                ),
              ),
              const Divider(height: 20),
              SummaryRow(TransactionStrings.itemsCount, '${items.length}'),
              SummaryRow(
                AppStrings.purchasesSubtotal,
                Formatters.currency(purchase.subtotal),
              ),
              SummaryRow(AppStrings.discount, Formatters.currency(_discount)),
              SummaryRow(
                AppStrings.remaining,
                Formatters.currency(remaining),
                valueColor:
                    remaining > 0.005 ? AppColors.danger : AppColors.success,
              ),
            ],
          ),
        );
      },
    );
  }
}
