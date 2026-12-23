import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../daos/product_dao.dart';
import '../database/app_database.dart';
import '../models/product.dart';

class ProductRepository {
  final ProductDao _dao;

  ProductRepository({ProductDao? dao})
      : _dao = dao ?? AppDatabase.instance.products;

  Future<Result<List<Product>>> getAll() =>
      guard(_dao.getAll, message: AppStrings.productsLoadFailed);

  Future<Result<List<Product>>> search(String query) => guard(
        () => _dao.search(query),
    message: AppStrings.productsSearchFailed,
  );

  Future<Result<Product?>> getByBarcode(String barcode) => guard(
        () => _dao.getByBarcode(barcode),
    message: AppStrings.posSearchError,
  );

  Future<Result<Product?>> findAnyByBarcode(String barcode) => guard(
        () => _dao.findAnyByBarcode(barcode),
    message: AppStrings.posSearchError,
  );

  Future<Result<List<Product>>> getByCategory(int categoryId) => guard(
        () => _dao.getByCategory(categoryId),
    message: AppStrings.productsLoadFailed,
  );

  Future<Result<void>> add(Product product) => guard(
        () async {
      await _dao.insert(product);
    },
    message: AppStrings.productsSaveFailed,
    duplicateMessage: AppStrings.productDuplicateBarcode,
  );

  Future<Result<void>> update(Product product) => guard(
        () async {
      await _dao.update(product);
    },
    message: AppStrings.productsSaveFailed,
    duplicateMessage: AppStrings.productDuplicateBarcode,
  );

  Future<Result<void>> delete(int id) => guard(
        () async {
      await _dao.softDelete(id);
    },
    message: AppStrings.productsDeleteFailed,
  );

  Future<Result<List<Product>>> getLowStock() => guard(
    _dao.getLowStock,
    message: AppStrings.productsLowStockFailed,
  );

  Future<Result<List<Product>>> getInactiveProducts() => guard(
    _dao.getInactive,
    message: AppStrings.inactiveLoadFailed,
  );

  Future<Result<void>> restoreProduct(int id) => guard(
        () async {
      await _dao.restore(id);
    },
    message: AppStrings.inactiveRestoreFailed,
  );
}
