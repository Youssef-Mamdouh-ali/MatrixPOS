import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/expense.dart';
import '../../../data/repositories/expense_repository.dart';
import 'expenses_state.dart';

class ExpensesCubit extends Cubit<ExpensesState> {
  final ExpenseRepository _repository;
  int _requestId = 0;

  ExpensesCubit({required ExpenseRepository repository})
      : _repository = repository,
        super(
          ExpensesState(
            month: DateTime(DateTime.now().year, DateTime.now().month),
          ),
        ) {
    load();
  }

  Future<void> load() async {
    final id = ++_requestId;
    emit(state.copyWith(isLoading: true, clearError: true));

    final month = state.month;
    final result = await _repository.getBetween(
      month,
      DateTime(month.year, month.month + 1),
    );

    if (isClosed || id != _requestId) return;

    emit(
      state.copyWith(
        expenses: result.dataOrNull ?? const [],
        isLoading: false,
        errorMessage: result.errorOrNull,
      ),
    );
  }

  Future<void> changeMonth(int offset) {
    final month = DateTime(state.month.year, state.month.month + offset);
    emit(state.copyWith(month: month, expenses: const []));
    return load();
  }

  Future<String?> add(Expense expense) async {
    final result = await _repository.add(expense);
    if (result.isFailure) return result.errorOrNull;

    if (!isClosed) {
      emit(state.copyWith(month: DateTime(expense.date.year, expense.date.month)));
      await load();
    }
    return null;
  }

  Future<String?> delete(int id) async {
    final result = await _repository.delete(id);
    if (result.isFailure) return result.errorOrNull;
    if (!isClosed) await load();
    return null;
  }
}
