import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/features/sales_returns/cubit/sales_returns_state.dart';
import 'package:bloc/bloc.dart';

import '../../../data/models/sales_return.dart';
import '../../../data/repositories/invoice_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/sales_return_repository.dart';
import '../../products/cubit/products_cubit.dart';

class SalesReturnCubit extends Cubit<SalesReturnState> {
  final SalesReturnRepository _repository;
  final ProductRepository _productRepository;
  final InvoiceRepository _invoiceRepository;
  final ProductsCubit _productsCubit;

  SalesReturnCubit({
    required SalesReturnRepository repository,
    required ProductRepository productRepository,
    required InvoiceRepository invoiceRepository,
    required ProductsCubit productsCubit,
  })  : _repository = repository,
        _productRepository = productRepository,
        _invoiceRepository = invoiceRepository,
        _productsCubit = productsCubit,
        super(SalesReturnInitial());

  void addItem({
    required int productId,
    required String productName,
    required int quantity,
    required double unitPrice,
  }) {
    if (quantity <= 0) {
      _setError(
        AppStrings.purchasesQtyPositive,
      );

      return;
    }

    if (unitPrice < 0) {
      _setError(
        AppStrings.valPriceNegative,
      );

      return;
    }

    final currentItems = _currentItems;

    final existingIndex = currentItems.indexWhere(
      (item) => item.productId == productId,
    );

    if (existingIndex != -1) {
      final existingItem = currentItems[existingIndex];

      final updatedItem = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );

      final updatedItems = [...currentItems];

      updatedItems[existingIndex] = updatedItem;

      _emitItems(updatedItems);

      return;
    }

    final item = SalesReturnItem(
      productId: productId,
      productName: productName,
      quantity: quantity,
      unitPrice: unitPrice,
    );

    _emitItems([
      ...currentItems,
      item,
    ]);
  }

  void updateQuantity({
    required int productId,
    required int quantity,
  }) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }

    final updatedItems = _currentItems.map((item) {
      if (item.productId == productId) {
        return item.copyWith(
          quantity: quantity,
        );
      }

      return item;
    }).toList();

    _emitItems(updatedItems);
  }

  void increaseQuantity(int productId) {
    final updatedItems = _currentItems.map((item) {
      if (item.productId == productId) {
        return item.copyWith(
          quantity: item.quantity + 1,
        );
      }

      return item;
    }).toList();

    _emitItems(updatedItems);
  }

  void decreaseQuantity(int productId) {
    final updatedItems = _currentItems
        .map((item) {
          if (item.productId == productId) {
            final newQuantity = item.quantity - 1;

            if (newQuantity <= 0) {
              return null;
            }

            return item.copyWith(
              quantity: newQuantity,
            );
          }

          return item;
        })
        .whereType<SalesReturnItem>()
        .toList();

    _emitItems(updatedItems);
  }

  void removeItem(int productId) {
    final updatedItems = _currentItems
        .where(
          (item) => item.productId != productId,
        )
        .toList();

    _emitItems(updatedItems);
  }

  void clear() {
    emit(
      SalesReturnLoaded(
        items: const [],
      ),
    );
  }

  Future<SalesReturn?> saveReturn({
    String? originalInvoiceNumber,
    String? reason,
  }) async {
    final items = _currentItems;

    if (items.isEmpty) {
      _setError(AppStrings.returnsMinOneProduct);
      return null;
    }

    for (final item in items) {
      if (item.quantity <= 0) {
        _setError(AppStrings.returnsInvalidItemQty(item.productName));
        return null;
      }
    }

    int? originalInvoiceId;
    final number = originalInvoiceNumber?.trim() ?? '';

    if (number.isNotEmpty) {
      final invoiceResult = await _invoiceRepository.getByNumber(number);

      if (invoiceResult.isFailure) {
        _setError(invoiceResult.errorOrNull ?? AppStrings.returnsSaveFailed);
        return null;
      }

      final invoice = invoiceResult.dataOrNull;

      if (invoice == null) {
        _setError(AppStrings.returnsInvoiceNotFound);
        return null;
      }

      originalInvoiceId = invoice.id;
    }

    emit(SalesReturnLoading());

    final now = DateTime.now();

    final salesReturn = SalesReturn(
      returnNumber: 'RET-${now.millisecondsSinceEpoch}',
      originalInvoiceId: originalInvoiceId,
      date: now,
      reason: reason,
      items: items,
    );

    final result = await _repository.createSalesReturn(salesReturn);

    if (result.isFailure) {
      emit(
        SalesReturnLoaded(
          items: items,
          errorMessage: result.errorOrNull ?? AppStrings.returnsSaveFailed,
        ),
      );
      return null;
    }

    await _productsCubit.loadProducts();

    emit(SalesReturnLoaded(items: const []));

    return salesReturn;
  }

  List<SalesReturnItem> get _currentItems {
    final currentState = state;

    if (currentState is SalesReturnLoaded) {
      return currentState.items;
    }

    return const [];
  }

  void _emitItems(
    List<SalesReturnItem> items,
  ) {
    emit(
      SalesReturnLoaded(
        items: items,
      ),
    );
  }

  void _setError(String message) {
    emit(
      SalesReturnLoaded(
        items: _currentItems,
        errorMessage: message,
      ),
    );
  }

  Future<void> addByBarcode(String barcode) async {
    final trimmed = barcode.trim();
    if (trimmed.isEmpty) return;

    final result = await _productRepository.getByBarcode(trimmed);

    if (result.isFailure) {
      _setError(result.errorOrNull ?? AppStrings.posSearchError);
      return;
    }

    final product = result.dataOrNull;

    if (product == null || product.id == null) {
      _setError(AppStrings.returnsBarcodeNotFound);
      return;
    }

    addItem(
      productId: product.id!,
      productName: product.name,
      quantity: 1,
      unitPrice: product.price,
    );
  }
}
