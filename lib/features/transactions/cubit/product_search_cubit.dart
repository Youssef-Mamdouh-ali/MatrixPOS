import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/result.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';

class ProductSearchState {
  final String query;
  final bool isLoading;
  final List<Product> results;
  final String? errorMessage;

  const ProductSearchState({
    this.query = '',
    this.isLoading = false,
    this.results = const [],
    this.errorMessage,
  });
}

class ProductSearchCubit extends Cubit<ProductSearchState> {
  final ProductRepository _repository;

  int _requestId = 0;

  ProductSearchCubit({required ProductRepository repository})
      : _repository = repository,
        super(const ProductSearchState());

  Future<void> search(String input) async {
    final query = input.trim();
    final id = ++_requestId;

    if (query.isEmpty) {
      emit(const ProductSearchState());
      return;
    }

    emit(ProductSearchState(query: query, isLoading: true));

    final result = await _repository.search(query);

    if (isClosed || id != _requestId) return;

    emit(
      ProductSearchState(
        query: query,
        results: result.dataOrNull ?? const [],
        errorMessage: result.errorOrNull,
      ),
    );
  }

  Future<Result<Product?>> findByBarcode(String barcode) =>
      _repository.getByBarcode(barcode);
}
