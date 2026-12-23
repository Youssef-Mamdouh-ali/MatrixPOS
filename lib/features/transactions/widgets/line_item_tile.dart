import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_icon_badge.dart';
import '../transaction_strings.dart';
import 'number_field.dart';

class LineItemTile extends StatelessWidget {
  final String name;
  final double unitPrice;
  final int quantity;
  final double total;
  final FocusNode returnFocus;
  final bool Function(int quantity) onQuantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  final ValueChanged<double>? onUnitPrice;

  const LineItemTile({
    super.key,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.total,
    required this.returnFocus,
    required this.onQuantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    this.onUnitPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final badge = AppIconBadge(
            icon: Icons.inventory_2_outlined,
            size: 42,
            iconSize: 21,
            background: AppColors.primary.withValues(alpha: 0.10),
            color: AppColors.primary,
          );

          if (constraints.maxWidth >= 600) {
            return Row(
              children: [
                badge,
                const SizedBox(width: 12),
                Expanded(child: _title()),
                if (onUnitPrice != null) ...[
                  const SizedBox(width: 10),
                  _priceField(),
                ],
                const SizedBox(width: 10),
                _stepper(),
                const SizedBox(width: 10),
                SizedBox(width: 110, child: _total()),
                _removeButton(),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  badge,
                  const SizedBox(width: 12),
                  Expanded(child: _title()),
                  _removeButton(),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  if (onUnitPrice != null) _priceField(),
                  _stepper(),
                  SizedBox(width: 110, child: _total()),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _title() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.cardTitle,
        ),
        if (onUnitPrice == null) ...[
          const SizedBox(height: 3),
          Text(
            AppStrings.posPerUnit(Formatters.currency(unitPrice)),
            style: AppTextStyles.caption,
          ),
        ],
      ],
    );
  }

  Widget _priceField() {
    return SizedBox(
      width: 110,
      child: NumberField(
        value: unitPrice,
        label: TransactionStrings.unitPrice,
        returnFocus: returnFocus,
        onChanged: (value) {
          onUnitPrice!(value);
          return true;
        },
      ),
    );
  }

  Widget _stepper() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: AppStrings.posDecrease,
          visualDensity: VisualDensity.compact,
          onPressed: onDecrement,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 62,
          child: NumberField(
            value: quantity.toDouble(),
            isInteger: true,
            min: 1,
            returnFocus: returnFocus,
            onChanged: (value) => onQuantity(value.toInt()),
          ),
        ),
        IconButton(
          tooltip: AppStrings.posIncrease,
          visualDensity: VisualDensity.compact,
          onPressed: onIncrement,
          icon: const Icon(Icons.add_circle_outline,
              color: AppColors.primaryDark),
        ),
      ],
    );
  }

  Widget _total() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(Formatters.currency(total), style: AppTextStyles.price),
    );
  }

  Widget _removeButton() {
    return IconButton(
      tooltip: AppStrings.posRemoveItem,
      onPressed: onRemove,
      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
    );
  }
}
