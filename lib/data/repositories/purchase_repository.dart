import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../daos/purchase_dao.dart';
import '../database/app_database.dart';
import '../models/purchase_invoice.dart';

class PurchaseRepository {
  final PurchaseDao _dao;

  PurchaseRepository({PurchaseDao? dao})
      : _dao = dao ?? AppDatabase.instance.purchases;

  Future<Result<int>> create(PurchaseInvoice invoice) => guard(
        () => _dao.create(invoice),
    message: AppStrings.purchasesSaveFailed,
  );

  Future<Result<List<PurchaseInvoice>>> getAll({
    DateTime? from,
    DateTime? to,
  }) =>
      guard(
            () => _dao.getAll(from: from, to: to),
        message: AppStrings.purchasesLoadFailed,
      );

  Future<Result<List<PurchaseInvoiceItem>>> getItems(int invoiceId) => guard(
        () => _dao.getItems(invoiceId),
    message: AppStrings.purchaseItemsLoadFailed,
  );

  Future<Result<double>> getTodayTotal() => guard(
    _dao.getTodayTotal,
    message: AppStrings.todayPurchasesFailed,
  );

  Future<Result<String>> nextNumber(DateTime now) => guard(
        () => _dao.nextNumber(now),
    message: AppStrings.purchasesSaveFailed,
  );
}