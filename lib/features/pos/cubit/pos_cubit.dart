import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_config.dart';
import '../../../data/models/invoice.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/invoice_repository.dart';
import '../../../data/repositories/product_repository.dart';
import 'pos_state.dart';

class PosCubit extends Cubit<PosState> {
  final ProductRepository _productRepository;
  final InvoiceRepository _invoiceRepository;

  final Map<int, int> _stock = {};

  bool _checkingOut = false;

  Invoice? _lastInvoice;

  Invoice? get lastInvoice => _lastInvoice;

  PosCubit({
    required ProductRepository productRepository,
    required InvoiceRepository invoiceRepository,
  })  : _productRepository = productRepository,
        _invoiceRepository = invoiceRepository,
        super(const PosLoaded(cartItems: []));

  PosLoaded get _currentState {
    final s = state;
    return s is PosLoaded ? s : const PosLoaded(cartItems: []);
  }

  Future<bool> handleBarcodeScanned(String barcode) async {
    final trimmed = barcode.trim();
    if (trimmed.isEmpty) return false;

    final result = await _productRepository.getByBarcode(trimmed);

    if (result.isFailure) {
      _emitError(result.errorOrNull ?? AppStrings.posSearchError);
      return false;
    }

    final product = result.dataOrNull;

    if (product == null) {
      _emitError(AppStrings.posBarcodeNotFound(trimmed));
      return false;
    }

    if (!AppConfig.allowNegativeStock && product.quantity <= 0) {
      _emitError(AppStrings.posOutOfStock(product.name));
      return false;
    }

    return _addToCart(product);
  }

  bool _addToCart(Product product) {
    final current = _currentState;
    final items = List<InvoiceItem>.from(current.cartItems);

    _stock[product.id!] = product.quantity;

    final index = items.indexWhere((i) => i.productId == product.id);

    if (index != -1) {
      final existing = items[index];
      final newQuantity = existing.quantity + 1;

      if (!AppConfig.allowNegativeStock && newQuantity > product.quantity) {
        _emitError(AppStrings.posExceedsStock(product.name));
        return false;
      }

      items[index] = InvoiceItem(
        productId: existing.productId,
        productName: existing.productName,
        quantity: newQuantity,
        unitPrice: existing.unitPrice,
      );
    } else {
      items.add(
        InvoiceItem(
          productId: product.id!,
          productName: product.name,
          quantity: 1,
          unitPrice: product.price,
        ),
      );
    }

    emit(current.copyWith(cartItems: items, clearError: true));
    return true;
  }

  void incrementItem(int index) {
    final current = _currentState;
    if (index < 0 || index >= current.cartItems.length) return;

    final item = current.cartItems[index];
    final available = _stock[item.productId];

    if (!AppConfig.allowNegativeStock &&
        available != null &&
        item.quantity + 1 > available) {
      _emitError(AppStrings.posExceedsStock(item.productName));
      return;
    }

    updateQuantity(index, item.quantity + 1);
  }

  bool setQuantity(int index, int quantity) {
    final current = _currentState;
    if (index < 0 || index >= current.cartItems.length) return false;

    final item = current.cartItems[index];
    final available = _stock[item.productId];

    if (!AppConfig.allowNegativeStock &&
        available != null &&
        quantity > available) {
      _emitError(AppStrings.posExceedsStock(item.productName));
      return false;
    }

    updateQuantity(index, quantity);
    return true;
  }

  void updateQuantity(int index, int newQuantity) {
    final current = _currentState;
    if (index < 0 || index >= current.cartItems.length) return;

    final items = List<InvoiceItem>.from(current.cartItems);

    if (newQuantity <= 0) {
      _stock.remove(items[index].productId);
      items.removeAt(index);
      emit(current.copyWith(cartItems: items, clearError: true));
      return;
    }

    final item = items[index];
    items[index] = InvoiceItem(
      productId: item.productId,
      productName: item.productName,
      quantity: newQuantity,
      unitPrice: item.unitPrice,
    );

    emit(current.copyWith(cartItems: items, clearError: true));
  }

  void removeItem(int index) {
    final current = _currentState;
    if (index < 0 || index >= current.cartItems.length) return;

    final items = List<InvoiceItem>.from(current.cartItems);
    _stock.remove(items[index].productId);
    items.removeAt(index);

    emit(current.copyWith(cartItems: items, clearError: true));
  }

  void clearCart() {
    _stock.clear();
    emit(const PosLoaded(cartItems: []));
  }

  void clearError() {
    final current = _currentState;
    if (current.errorMessage == null) return;
    emit(current.copyWith(clearError: true));
  }

  Future<Invoice?> checkout() async {
    if (_checkingOut) return null;

    final current = _currentState;
    if (current.cartItems.isEmpty) return null;

    _checkingOut = true;
    emit(current.copyWith(isProcessing: true, clearError: true));

    try {
      final now = DateTime.now();

      final numberResult = await _invoiceRepository.nextNumber(now);
      final invoiceNumber =
          numberResult.dataOrNull ?? DateFormat('yyyyMMdd-HHmmss').format(now);

      final invoice = Invoice(
        invoiceNumber: invoiceNumber,
        date: now,
        total: current.total,
        paidAmount: current.total,
        items: List.of(current.cartItems),
      );

      final result = await _invoiceRepository.create(invoice);

      if (result.isFailure) {
        emit(
          _currentState.copyWith(
            isProcessing: false,
            errorMessage: result.errorOrNull ?? AppStrings.posCheckoutFailed,
          ),
        );
        return null;
      }

      _stock.clear();
      _lastInvoice = invoice;
      emit(const PosLoaded(cartItems: []));
      return invoice;
    } finally {
      _checkingOut = false;
    }
  }

  void _emitError(String message) {
    emit(_currentState.copyWith(errorMessage: message));
  }
}
