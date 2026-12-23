import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:bloc/bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final ProductRepository _repository;

  ProductsCubit({
    required ProductRepository repository,
  })  : _repository = repository,
        super(const ProductsInitial()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    final currentState = state;

    String searchQuery = '';

    if (currentState is ProductsLoaded) {
      searchQuery = currentState.searchQuery;
    }

    emit(const ProductsLoading());

    final result = searchQuery.isEmpty
        ? await _repository.getAll()
        : await _repository.search(searchQuery);

    if (result.isSuccess) {
      emit(
        ProductsLoaded(
          products: result.dataOrNull ?? [],
          searchQuery: searchQuery,
        ),
      );
    } else {
      emit(
        ProductsError(
          result.errorOrNull ?? AppStrings.productsLoadFailed,
        ),
      );
    }
  }

  Future<void> search(String query) async {
    final searchQuery = query.trim();

    final result = searchQuery.isEmpty
        ? await _repository.getAll()
        : await _repository.search(searchQuery);

    if (result.isSuccess) {
      emit(
        ProductsLoaded(
          products: result.dataOrNull ?? [],
          searchQuery: searchQuery,
        ),
      );
    } else {
      emit(
        ProductsError(
          result.errorOrNull ?? AppStrings.productsSearchFailed,
        ),
      );
    }
  }

  Future<String?> saveProduct(Product product) async {
    final result = product.id == null
        ? await _repository.add(product)
        : await _repository.update(product);

    if (result.isSuccess) {
      await loadProducts();
      return null;
    }

    if (result.failureOrNull is DuplicateFailure) {
      final active =
          (await _repository.getByBarcode(product.barcode)).dataOrNull;

      if (active != null) {
        return 'الباركود ${product.barcode} مسجل بالفعل للمنتج "${active.name}".';
      }

      final hidden =
          (await _repository.findAnyByBarcode(product.barcode)).dataOrNull;

      if (hidden != null) {
        return 'الباركود ${product.barcode} مسجل لمنتج مخفي "${hidden.name}".\n'
            'استعده من المنتجات المخفية أو استخدم باركود تاني.';
      }
    }

    return result.errorOrNull ?? AppStrings.productsSaveFailed;
  }

  Future<bool> deleteProduct(int id) async {
    final result = await _repository.delete(id);

    if (result.isFailure) {
      emit(
        ProductsError(
          result.errorOrNull ?? AppStrings.productsDeleteFailed,
        ),
      );

      return false;
    }

    await loadProducts();

    return true;
  }
}
