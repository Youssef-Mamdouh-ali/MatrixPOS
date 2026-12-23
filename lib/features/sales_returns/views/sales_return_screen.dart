import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/core/widgets/confirm_dialog.dart';
import 'package:MatrixPOS/services/printing/printer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/sales_return.dart';
import '../../transactions/transaction_strings.dart';
import '../../transactions/widgets/line_item_tile.dart';
import '../../transactions/widgets/product_entry_area.dart';
import '../../transactions/widgets/saved_dialog.dart';
import '../../transactions/widgets/summary_panel.dart';
import '../../transactions/widgets/transaction_scaffold.dart';
import '../cubit/sales_returns_cubit.dart';
import '../cubit/sales_returns_state.dart';

class SalesReturnsScreen extends StatefulWidget {
  const SalesReturnsScreen({super.key});

  @override
  State<SalesReturnsScreen> createState() => _SalesReturnsScreenState();
}

class _SalesReturnsScreenState extends State<SalesReturnsScreen> {
  final _invoiceController = TextEditingController();
  final _barcodeFocus = FocusNode();

  String? _selectedReason;

  @override
  void dispose() {
    _invoiceController.dispose();
    _barcodeFocus.dispose();
    super.dispose();
  }

  void _resetFields() {
    _invoiceController.clear();
    _selectedReason = null;
  }

  Future<void> _save() async {
    final salesReturn = await context.read<SalesReturnCubit>().saveReturn(
          originalInvoiceNumber: _invoiceController.text,
          reason: _selectedReason,
        );

    if (!mounted) return;
    if (salesReturn == null) {
      _barcodeFocus.requestFocus();
      return;
    }

    setState(_resetFields);

    await showSavedDialog(
      context,
      title: AppStrings.returnsSavedTitle,
      message: AppStrings.returnsSavedMessage,
      numberLabel: AppStrings.returnNumberLabel(salesReturn.returnNumber),
      newLabel: AppStrings.returnsNew,
      onPrint: () => _print(salesReturn),
    );

    if (mounted) _barcodeFocus.requestFocus();
  }

  Future<void> _print(SalesReturn salesReturn) async {
    await PrinterService.instance.generateAndPrintSalesReturn(salesReturn);
  }

  Future<void> _clear() async {
    final cubit = context.read<SalesReturnCubit>();

    final confirmed = await showConfirmDialog(
      context,
      title: TransactionStrings.clearTitle,
      message: TransactionStrings.clearMessage,
      confirmLabel: AppStrings.clear,
    );
    if (!mounted) return;
    if (confirmed) {
      cubit.clear();
      setState(_resetFields);
    }
    _barcodeFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SalesReturnCubit>();

    return BlocBuilder<SalesReturnCubit, SalesReturnState>(
      builder: (context, state) {
        final loaded = state is SalesReturnLoaded ? state : null;
        final items = loaded?.items ?? const <SalesReturnItem>[];
        final busy = state is SalesReturnLoading;

        return TransactionScaffold(
          icon: Icons.assignment_return_rounded,
          title: TransactionStrings.returnTitle,
          subtitle: TransactionStrings.returnSubtitle,
          onSave: _save,
          items: ProductEntryArea(
            focusNode: _barcodeFocus,
            errorMessage: loaded?.errorMessage,
            onProduct: (product) => cubit.addByBarcode(product.barcode),
            onUnknownCode: cubit.addByBarcode,
            child: busy
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? const AppEmptyState(
                        icon: Icons.assignment_return_outlined,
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
                            unitPrice: item.unitPrice,
                            quantity: item.quantity,
                            total: item.subtotal,
                            returnFocus: _barcodeFocus,
                            onQuantity: (q) {
                              cubit.updateQuantity(productId: id, quantity: q);
                              return true;
                            },
                            onIncrement: () => cubit.increaseQuantity(id),
                            onDecrement: () => cubit.decreaseQuantity(id),
                            onRemove: () => cubit.removeItem(id),
                          );
                        },
                      ),
          ),
          summary: SummaryPanel(
            total: loaded?.total ?? 0,
            actionLabel: AppStrings.returnsSave,
            actionIcon: Icons.assignment_return_rounded,
            onAction: items.isEmpty ? null : _save,
            onClear: items.isEmpty ? null : _clear,
            children: [
              TextField(
                controller: _invoiceController,
                decoration: const InputDecoration(
                  labelText: AppStrings.returnsOriginalInvoice,
                  hintText: AppStrings.returnsInvoiceHint,
                  prefixIcon: Icon(Icons.receipt_outlined),
                ),
                onSubmitted: (_) => _barcodeFocus.requestFocus(),
                onTapOutside: (_) => _barcodeFocus.requestFocus(),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedReason),
                initialValue: _selectedReason,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: AppStrings.returnsReason,
                  prefixIcon: Icon(Icons.help_outline_rounded),
                ),
                items: [
                  for (final reason in AppStrings.returnReasons)
                    DropdownMenuItem(value: reason, child: Text(reason)),
                ],
                onChanged: (value) {
                  setState(() => _selectedReason = value);
                  _barcodeFocus.requestFocus();
                },
              ),
              const Divider(height: 28),
              SummaryRow(TransactionStrings.itemsCount, '${items.length}'),
              SummaryRow(
                TransactionStrings.unitsCount,
                '${items.fold<int>(0, (sum, item) => sum + item.quantity)}',
              ),
            ],
          ),
        );
      },
    );
  }
}
