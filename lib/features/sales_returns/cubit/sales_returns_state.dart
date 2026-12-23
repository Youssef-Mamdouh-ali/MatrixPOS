import '../../../data/models/sales_return.dart';

sealed class SalesReturnState {}

class SalesReturnInitial extends SalesReturnState {}

class SalesReturnLoading extends SalesReturnState {}

class SalesReturnLoaded extends SalesReturnState {
  final List<SalesReturnItem> items;
  final String? errorMessage;

  SalesReturnLoaded({
    this.items = const [],
    this.errorMessage,
  });

  double get total {
    return items.fold(
      0,
          (sum, item) => sum + item.subtotal,
    );
  }

  bool get isEmpty => items.isEmpty;

  SalesReturnLoaded copyWith({
    List<SalesReturnItem>? items,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SalesReturnLoaded(
      items: items ?? this.items,
      errorMessage:
      clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class SalesReturnError extends SalesReturnState {
  final String message;

  SalesReturnError(this.message);
}