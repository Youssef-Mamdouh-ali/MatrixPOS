part of 'inactive_products_cubit.dart';

@immutable
sealed class InactiveProductsState {}

final class InactiveProductsInitial extends InactiveProductsState {}

final class InactiveProductsLoading extends InactiveProductsState {}

final class InactiveProductsLoaded extends InactiveProductsState {
  final List<Product> products;

  InactiveProductsLoaded({
    required this.products,
  });
}

final class InactiveProductsError extends InactiveProductsState {
  final String message;

  InactiveProductsError(this.message);
}
