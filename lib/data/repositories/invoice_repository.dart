import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../daos/invoice_dao.dart';
import '../database/app_database.dart';
import '../models/invoice.dart';

class InvoiceRepository {
  final InvoiceDao _dao;

  InvoiceRepository({InvoiceDao? dao})
      : _dao = dao ?? AppDatabase.instance.invoices;

  Future<Result<int>> create(Invoice invoice) => guard(
        () => _dao.create(invoice),
    message: AppStrings.posCheckoutFailed,
  );

  Future<Result<List<Invoice>>> getAll({DateTime? from, DateTime? to}) => guard(
        () => _dao.getAll(from: from, to: to),
    message: AppStrings.invoicesLoadFailed,
  );

  Future<Result<List<InvoiceItem>>> getItems(int invoiceId) => guard(
        () => _dao.getItems(invoiceId),
    message: AppStrings.invoiceItemsLoadFailed,
  );

  Future<Result<double>> getTodayTotal() => guard(
    _dao.getTodayTotal,
    message: AppStrings.todaySalesFailed,
  );

  Future<Result<String>> nextNumber(DateTime now) => guard(
        () => _dao.nextNumber(now),
    message: AppStrings.posCheckoutFailed,
  );

  Future<Result<Invoice?>> getByNumber(String number) => guard(
        () => _dao.getByNumber(number),
    message: AppStrings.invoicesLoadFailed,
  );
}