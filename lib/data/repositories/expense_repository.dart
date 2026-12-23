import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../../features/expenses/expense_strings.dart';
import '../daos/expense_dao.dart';
import '../database/app_database.dart';
import '../models/expense.dart';

class ExpenseRepository {
  final ExpenseDao _dao;

  ExpenseRepository({ExpenseDao? dao})
      : _dao = dao ?? ExpenseDao(() => AppDatabase.instance.database);

  Future<Result<List<Expense>>> getBetween(DateTime from, DateTime to) => guard(
        () => _dao.getBetween(from, to),
        message: ExpenseStrings.loadFailed,
      );

  Future<Result<void>> add(Expense expense) => guard(
        () => _dao.insert(expense),
        message: ExpenseStrings.saveFailed,
      );

  Future<Result<void>> delete(int id) => guard(
        () => _dao.delete(id),
        message: ExpenseStrings.deleteFailed,
      );
}
