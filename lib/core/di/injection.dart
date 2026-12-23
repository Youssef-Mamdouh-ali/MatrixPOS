import 'package:get_it/get_it.dart';

import '../../data/repositories/category_repository.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/invoice_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/purchase_repository.dart';
import '../../data/repositories/sales_return_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/stats_repository.dart';
import '../../features/categories/cubit/categories_cubit.dart';
import '../../features/expenses/cubit/expenses_cubit.dart';
import '../../features/invoices/cubit/invoices_cubit.dart';
import '../../features/pos/cubit/pos_cubit.dart';
import '../../features/products/cubit/inactiveProductsCubit/inactive_products_cubit.dart';
import '../../features/products/cubit/products_cubit.dart';
import '../../features/purchases/cubit/purchases_cubit.dart';
import '../../features/sales_returns/cubit/sales_returns_cubit.dart';
import '../../features/security/stats_lock_service.dart';
import '../../features/statistics/cubit/statistics_cubit.dart';
import '../../features/transactions/cubit/product_search_cubit.dart';

final GetIt getIt = GetIt.instance;

void setupDependencies() {
  _registerRepositories();
  _registerServices();
  _registerCubits();
}

void _registerRepositories() {
  getIt
    ..registerLazySingleton<ProductRepository>(() => ProductRepository())
    ..registerLazySingleton<CategoryRepository>(() => CategoryRepository())
    ..registerLazySingleton<InvoiceRepository>(() => InvoiceRepository())
    ..registerLazySingleton<PurchaseRepository>(() => PurchaseRepository())
    ..registerLazySingleton<SalesReturnRepository>(
      () => SalesReturnRepository(),
    )
    ..registerLazySingleton<ExpenseRepository>(() => ExpenseRepository())
    ..registerLazySingleton<StatsRepository>(() => StatsRepository())
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepository());
}

void _registerServices() {
  getIt.registerLazySingleton<StatsLockService>(
    () => StatsLockService(settings: getIt<SettingsRepository>()),
  );
}

void _registerCubits() {
  getIt
    ..registerFactory<ProductsCubit>(
      () => ProductsCubit(repository: getIt<ProductRepository>()),
    )
    ..registerFactory<CategoriesCubit>(
      () => CategoriesCubit(repository: getIt<CategoryRepository>()),
    )
    ..registerFactory<PosCubit>(
      () => PosCubit(
        productRepository: getIt<ProductRepository>(),
        invoiceRepository: getIt<InvoiceRepository>(),
      ),
    )
    ..registerFactoryParam<PurchaseCubit, ProductsCubit, void>(
      (productsCubit, _) => PurchaseCubit(
        repository: getIt<PurchaseRepository>(),
        productsCubit: productsCubit,
      ),
    )
    ..registerFactoryParam<SalesReturnCubit, ProductsCubit, void>(
      (productsCubit, _) => SalesReturnCubit(
        repository: getIt<SalesReturnRepository>(),
        productRepository: getIt<ProductRepository>(),
        invoiceRepository: getIt<InvoiceRepository>(),
        productsCubit: productsCubit,
      ),
    )
    ..registerFactory<InvoicesCubit>(
      () => InvoicesCubit(repository: getIt<InvoiceRepository>()),
    )
    ..registerFactory<ExpensesCubit>(
      () => ExpensesCubit(repository: getIt<ExpenseRepository>()),
    )
    ..registerFactory<StatisticsCubit>(
      () => StatisticsCubit(repository: getIt<StatsRepository>()),
    )
    ..registerFactory<ProductSearchCubit>(
      () => ProductSearchCubit(repository: getIt<ProductRepository>()),
    )
    ..registerFactory<InactiveProductsCubit>(
      () => InactiveProductsCubit(repository: getIt<ProductRepository>()),
    );
}
