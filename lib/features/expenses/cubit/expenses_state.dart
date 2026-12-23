import '../../../data/models/expense.dart';

class ExpensesState {
  final DateTime month;
  final List<Expense> expenses;
  final bool isLoading;
  final String? errorMessage;

  const ExpensesState({
    required this.month,
    this.expenses = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  double get total =>
      expenses.fold<double>(0, (sum, expense) => sum + expense.amount);

  ExpensesState copyWith({
    DateTime? month,
    List<Expense>? expenses,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExpensesState(
      month: month ?? this.month,
      expenses: expenses ?? this.expenses,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
