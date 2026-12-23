import '../../../data/models/invoice.dart';

sealed class PosState {
  const PosState();
}

class PosInitial extends PosState {
  const PosInitial();
}

class PosLoading extends PosState {
  const PosLoading();
}

class PosLoaded extends PosState {
  final List<InvoiceItem> cartItems;
  final String? errorMessage;

  final bool isProcessing;

  const PosLoaded({
    required this.cartItems,
    this.errorMessage,
    this.isProcessing = false,
  });

  double get total => cartItems.fold(0, (sum, item) => sum + item.subtotal);

  int get totalQuantity =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);

  bool get isCartEmpty => cartItems.isEmpty;

  PosLoaded copyWith({
    List<InvoiceItem>? cartItems,
    String? errorMessage,
    bool clearError = false,
    bool? isProcessing,
  }) {
    return PosLoaded(
      cartItems: cartItems ?? this.cartItems,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

class PosError extends PosState {
  final String message;

  const PosError(this.message);
}
