import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../transaction_strings.dart';

class SummaryPanel extends StatelessWidget {
  final List<Widget> children;
  final double total;
  final String actionLabel;
  final IconData actionIcon;

  final VoidCallback? onAction;
  final VoidCallback? onClear;

  const SummaryPanel({
    super.key,
    required this.children,
    required this.total,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      withShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_outlined, color: AppColors.primary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  TransactionStrings.summary,
                  style: AppTextStyles.sectionTitle,
                ),
              ),
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.delete_sweep_outlined, size: 19),
                label: const Text(AppStrings.clear),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              ),
            ],
          ),
          const Divider(height: 20),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Text(AppStrings.total, style: AppTextStyles.sectionTitle),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    Formatters.currency(total),
                    style: AppTextStyles.amountLarge,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: onAction,
              icon: Icon(actionIcon),
              label: Text(actionLabel, style: AppTextStyles.buttonLarge),
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: AppColors.divider,
                disabledForegroundColor: AppColors.disabledText,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            TransactionStrings.saveShortcut,
            textAlign: TextAlign.center,
            style: AppTextStyles.captionHint,
          ),
        ],
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const SummaryRow(this.label, this.value, {super.key, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Text(
            value,
            style: AppTextStyles.bodyBold.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
