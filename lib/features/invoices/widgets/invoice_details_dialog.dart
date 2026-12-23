import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/invoice.dart';
import '../../../features/invoices/cubit/invoices_cubit.dart';
import '../../../services/printing/printer_service.dart';

Future<void> showInvoiceDetailsDialog(
  BuildContext context,
  Invoice invoice,
) async {
  final cubit = context.read<InvoicesCubit>();

  final items = await cubit.getInvoiceItems(
    invoice.id!,
  );

  if (!context.mounted) return;

  if (items == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.invoiceItemsLoadFailed)),
    );
    return;
  }

  final fullInvoice = Invoice(
    id: invoice.id,
    invoiceNumber: invoice.invoiceNumber,
    date: invoice.date,
    total: invoice.total,
    discount: invoice.discount,
    paidAmount: invoice.paidAmount,
    items: items,
  );

  await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(
        AppStrings.invoiceRowTitle(fullInvoice.invoiceNumber),
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.dateLabel(
                DateFormat('yyyy-MM-dd HH:mm').format(fullInvoice.date),
              ),
            ),
            const Divider(),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final item in fullInvoice.items)
                      _InvoiceItemRow(item: item),
                  ],
                ),
              ),
            ),
            const Divider(),
            if (fullInvoice.discount > 0) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(AppStrings.discount),
                  Text(
                    '${fullInvoice.discount.toStringAsFixed(2)} ${AppStrings.currency}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.total,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${fullInvoice.total.toStringAsFixed(2)} ${AppStrings.currency}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(AppStrings.paid),
                Text(
                  '${fullInvoice.paidAmount.toStringAsFixed(2)} ${AppStrings.currency}',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  fullInvoice.paidAmount >= fullInvoice.total
                      ? AppStrings.change
                      : AppStrings.remaining,
                ),
                Text(
                  '${(fullInvoice.paidAmount - fullInvoice.total).abs().toStringAsFixed(2)} ${AppStrings.currency}',
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton.icon(
          onPressed: () async {
            try {
              await PrinterService.instance.generateAndPrintInvoice(
                fullInvoice,
              );
            } catch (e) {
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppStrings.printError(e),
                  ),
                  backgroundColor: AppColors.danger,
                ),
              );
            }
          },
          icon: const Icon(
            Icons.print_outlined,
          ),
          label: const Text(AppStrings.print),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(AppStrings.close),
        ),
      ],
    ),
  );
}

class _InvoiceItemRow extends StatelessWidget {
  final InvoiceItem item;

  const _InvoiceItemRow({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '${item.productName} × ${item.quantity}',
            ),
          ),
          Text(
            '${item.subtotal.toStringAsFixed(2)} ${AppStrings.currency}',
          ),
        ],
      ),
    );
  }
}
