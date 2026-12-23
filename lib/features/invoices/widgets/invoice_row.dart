import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/invoice.dart';

class InvoiceRow extends StatelessWidget {
  final Invoice invoice;
  final VoidCallback onTap;

  const InvoiceRow({super.key, required this.invoice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final remaining = invoice.total - invoice.paidAmount;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: SizedBox(
        width: 72,
        child: Text(
          DateFormat('hh:mm a', 'ar').format(invoice.date),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ),
      title: Text(
        AppStrings.invoiceRowTitle(invoice.invoiceNumber),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: remaining > 0.009
          ? Text(
              '${AppStrings.remaining}: ${Formatters.currency(remaining)}',
              style: const TextStyle(color: AppColors.danger, fontSize: 12),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Formatters.currency(invoice.total),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_left_rounded, color: AppColors.textHint),
        ],
      ),
    );
  }
}
