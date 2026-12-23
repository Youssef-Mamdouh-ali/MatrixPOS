import '../../../data/models/product.dart';

sealed class ProductsState {
  const ProductsState();
}

class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final String searchQuery;

  const ProductsLoaded({
    required this.products,
    required this.searchQuery,
  });
}

class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);
}
