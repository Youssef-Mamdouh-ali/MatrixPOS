import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../daos/sales_return_dao.dart';
import '../database/app_database.dart';
import '../models/sales_return.dart';

class SalesReturnRepository {
  final SalesReturnDao _dao;

  SalesReturnRepository({SalesReturnDao? dao})
      : _dao = dao ?? AppDatabase.instance.salesReturns;

  Future<Result<int>> createSalesReturn(SalesReturn salesReturn) => guard(
        () => _dao.create(salesReturn),
    message: AppStrings.returnsSaveFailed,
  );
}