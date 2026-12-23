import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/min_height.dart';
import '../../../core/widgets/page_header.dart';
import '../../../data/models/invoice.dart';
import '../cubit/invoices_cubit.dart';
import '../cubit/invoices_state.dart';
import '../widgets/invoice_details_dialog.dart';
import '../widgets/invoice_row.dart';
import '../widgets/invoices_filter.dart';
import '../widgets/invoices_total_card.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<InvoicesCubit>();
    _search.text = cubit.state.query;
    cubit.refreshInvoices();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: MinHeight(
        height: 560,
        child: Padding(
        padding: const EdgeInsets.all(20),
        child: BlocBuilder<InvoicesCubit, InvoicesState>(
          builder: (context, state) {
            final invoices = state.visibleInvoices;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(
                  icon: Icons.receipt_long_outlined,
                  title: AppStrings.invoicesTitle,
                  subtitle: AppStrings.invoicesCount(invoices.length),
                ),
                const SizedBox(height: 16),
                InvoicesTotalCard(
                  total: state.total,
                  filterTitle: state.currentFilter.label,
                ),
                const SizedBox(height: 16),
                InvoicesFilter(current: state.currentFilter),
                const SizedBox(height: 12),
                TextField(
                  controller: _search,
                  onChanged: context.read<InvoicesCubit>().search,
                  decoration: const InputDecoration(
                    hintText: AppStrings.pdfInvoiceNumber,
                    prefixIcon: Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(child: _buildList(state, invoices)),
              ],
            );
          },
        ),
      ),
      ),
    );
  }

  Widget _buildList(InvoicesState state, List<Invoice> invoices) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return AppErrorView(
        message: state.errorMessage!,
        onRetry: () => context.read<InvoicesCubit>().loadInvoices(),
      );
    }

    if (invoices.isEmpty) {
      return const AppEmptyState(
        icon: Icons.receipt_long_outlined,
        title: AppStrings.invoicesEmptyTitle,
        message: AppStrings.invoicesEmptyMessage,
      );
    }

    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListView.builder(
        itemCount: invoices.length,
        itemBuilder: (context, index) {
          final invoice = invoices[index];
          final startsNewDay = index == 0 ||
              !DateUtils.isSameDay(invoices[index - 1].date, invoice.date);

          final row = InvoiceRow(
            invoice: invoice,
            onTap: () => showInvoiceDetailsDialog(context, invoice),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (startsNewDay) _DayHeader(date: invoice.date),
              row,
              const Divider(height: 1),
            ],
          );
        },
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final DateTime date;

  const _DayHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceMuted,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        DateFormat('EEEE d MMMM yyyy', 'ar').format(date),
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
