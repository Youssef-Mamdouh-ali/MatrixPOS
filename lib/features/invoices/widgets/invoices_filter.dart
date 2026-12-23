import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/invoices_cubit.dart';
import '../cubit/invoices_state.dart';

class InvoicesFilter extends StatelessWidget {
  final InvoiceFilter current;

  const InvoicesFilter({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in InvoiceFilter.values)
          ChoiceChip(
            label: Text(filter.label),
            selected: filter == current,
            onSelected: (_) => context.read<InvoicesCubit>().setFilter(filter),
            selectedColor: AppColors.primary.withValues(alpha: 0.13),
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: filter == current ? AppColors.primary : AppColors.border,
            ),
          ),
      ],
    );
  }
}
