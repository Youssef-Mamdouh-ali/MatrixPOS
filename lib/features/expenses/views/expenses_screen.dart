import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/min_height.dart';
import '../../../core/widgets/page_header.dart';
import '../../../data/models/expense.dart';
import '../../security/pin_dialog.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import '../expense_strings.dart';
import '../widgets/expense_form_dialog.dart';
import '../../../core/di/injection.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ExpensesCubit>(),
      child: const _ExpensesView(),
    );
  }
}

class _ExpensesView extends StatelessWidget {
  const _ExpensesView();

  Future<void> _delete(BuildContext context, Expense expense) async {
    final cubit = context.read<ExpensesCubit>();

    if (!await requestStatsAccess(context) || !context.mounted) return;

    final confirmed = await showConfirmDialog(
      context,
      title: ExpenseStrings.deleteTitle,
      message: ExpenseStrings.deleteConfirm(expense.title),
      confirmLabel: AppStrings.delete,
    );
    if (!confirmed) return;

    final error = await cubit.delete(expense.id!);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExpensesCubit>();

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showExpenseFormDialog(context, cubit),
        icon: const Icon(Icons.add_rounded),
        label: const Text(ExpenseStrings.add),
      ),
      body: MinHeight(
        height: 480,
        child: Padding(
        padding: const EdgeInsets.all(24),
        child: BlocBuilder<ExpensesCubit, ExpensesState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(
                  icon: Icons.money_off_outlined,
                  title: ExpenseStrings.title,
                  subtitle: ExpenseStrings.subtitle,
                ),
                const SizedBox(height: 16),
                _MonthBar(state: state),
                const SizedBox(height: 16),
                Expanded(child: _buildList(context, state)),
              ],
            );
          },
        ),
      ),
      ),
    );
  }

  Widget _buildList(BuildContext context, ExpensesState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return AppErrorView(
        message: state.errorMessage!,
        onRetry: () => context.read<ExpensesCubit>().load(),
      );
    }

    if (state.expenses.isEmpty) {
      return const AppEmptyState(
        icon: Icons.money_off_outlined,
        title: ExpenseStrings.emptyTitle,
        message: ExpenseStrings.emptyMessage,
      );
    }

    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: state.expenses.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, index) {
          final expense = state.expenses[index];

          return ListTile(
            title: Text(expense.title),
            subtitle: Text(
              [
                Formatters.date(expense.date),
                if (expense.notes != null) expense.notes!,
              ].join(' - '),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Formatters.currency(expense.amount),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.delete,
                  onPressed: () => _delete(context, expense),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  final ExpensesState state;

  const _MonthBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExpensesCubit>();
    final now = DateTime.now();
    final isCurrent = !state.month.isBefore(DateTime(now.year, now.month));

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
        IconButton(
          tooltip: ExpenseStrings.previousMonth,
          onPressed: () => cubit.changeMonth(-1),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        Text(
          DateFormat('MMMM yyyy', 'ar').format(state.month),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        IconButton(
          tooltip: ExpenseStrings.nextMonth,
          onPressed: isCurrent ? null : () => cubit.changeMonth(1),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
          ],
        ),
        Text(
          '${ExpenseStrings.monthTotal}: ${Formatters.currency(state.total)}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
