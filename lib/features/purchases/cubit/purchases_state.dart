import '../../../data/models/purchase_invoice.dart';

sealed class PurchaseState {}

class PurchaseInitial extends PurchaseState {}

class PurchaseLoading extends PurchaseState {}

class PurchaseLoaded extends PurchaseState {
  final List<PurchaseInvoiceItem> items;
  final String? errorMessage;

  PurchaseLoaded({
    this.items = const [],
    this.errorMessage,
  });

  double get subtotal {
    return items.fold(
      0,
          (sum, item) => sum + item.subtotal,
    );
  }

  double get totalQuantity {
    return items.fold(
      0,
          (sum, item) => sum + item.quantity,
    );
  }

  bool get isEmpty => items.isEmpty;

  PurchaseLoaded copyWith({
    List<PurchaseInvoiceItem>? items,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PurchaseLoaded(
      items: items ?? this.items,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

}

class PurchaseError extends PurchaseState {
  final String message;

  PurchaseError(this.message);
}
