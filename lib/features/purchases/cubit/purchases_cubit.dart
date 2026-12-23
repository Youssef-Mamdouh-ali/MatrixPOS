import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/features/purchases/cubit/purchases_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../data/models/product.dart';
import '../../../data/models/purchase_invoice.dart';
import '../../../data/repositories/purchase_repository.dart';
import '../../products/cubit/products_cubit.dart';

class PurchaseCubit extends Cubit<PurchaseState> {
  final PurchaseRepository repository;
  final ProductsCubit productsCubit;

  PurchaseCubit({
    required this.repository,
    required this.productsCubit,
  }) : super(PurchaseInitial());

  bool _saving = false;

  void _fail(String message, PurchaseLoaded previous) {
    emit(PurchaseError(message));
    emit(previous);
  }

  PurchaseLoaded get _currentState {
    if (state is PurchaseLoaded) {
      return state as PurchaseLoaded;
    }

    return PurchaseLoaded();
  }

  void addProduct(Product product, {int quantity = 1}) {
    if (product.id == null) {
      _fail(AppStrings.purchasesInvalidProduct, _currentState);
      return;
    }

    if (quantity <= 0) {
      _fail(AppStrings.purchasesQtyPositive, _currentState);
      return;
    }

    final currentState = _currentState;
    final items = [...currentState.items];

    final existingIndex = items.indexWhere(
      (item) => item.productId == product.id,
    );

    if (existingIndex != -1) {
      final existingItem = items[existingIndex];

      items[existingIndex] = PurchaseInvoiceItem(
        productId: existingItem.productId,
        productName: existingItem.productName,
        quantity: existingItem.quantity + quantity,
        unitCost: existingItem.unitCost,
      );
    } else {
      items.add(
        PurchaseInvoiceItem(
          productId: product.id!,
          productName: product.name,
          quantity: quantity,
          unitCost: product.costPrice,
        ),
      );
    }

    emit(
      currentState.copyWith(
        items: items,
        clearError: true,
      ),
    );
  }

  void updateQuantity(
    int productId,
    int quantity,
  ) {
    final currentState = _currentState;

    if (quantity <= 0) {
      removeProduct(productId);
      return;
    }

    final items = currentState.items.map((item) {
      if (item.productId == productId) {
        return PurchaseInvoiceItem(
          productId: item.productId,
          productName: item.productName,
          quantity: quantity,
          unitCost: item.unitCost,
        );
      }

      return item;
    }).toList();

    emit(
      currentState.copyWith(
        items: items,
        clearError: true,
      ),
    );
  }

  void updateUnitCost(
    int productId,
    double unitCost,
  ) {
    if (unitCost < 0) {
      return;
    }

    final currentState = _currentState;

    final items = currentState.items.map((item) {
      if (item.productId == productId) {
        return PurchaseInvoiceItem(
          productId: item.productId,
          productName: item.productName,
          quantity: item.quantity,
          unitCost: unitCost,
        );
      }

      return item;
    }).toList();

    emit(
      currentState.copyWith(
        items: items,
        clearError: true,
      ),
    );
  }

  void removeProduct(int productId) {
    final currentState = _currentState;

    final items = currentState.items
        .where((item) => item.productId != productId)
        .toList();

    emit(
      currentState.copyWith(
        items: items,
        clearError: true,
      ),
    );
  }

  void clearCart() {
    emit(
      PurchaseLoaded(),
    );
  }

  Future<PurchaseInvoice?> savePurchaseInvoice({
    int? supplierId,
    double discount = 0,
    double paidAmount = 0,
  }) async {
    if (_saving) return null;

    final currentState = _currentState;

    if (currentState.items.isEmpty) {
      _fail(AppStrings.purchasesEmptyInvoice, currentState);
      return null;
    }

    if (discount < 0) {
      _fail(AppStrings.purchasesDiscountNegative, currentState);
      return null;
    }

    if (paidAmount < 0) {
      _fail(AppStrings.purchasesPaidNegative, currentState);
      return null;
    }

    final subtotal = currentState.subtotal;
    final total = subtotal - discount;

    if (total < 0) {
      _fail(AppStrings.purchasesDiscountTooBig, currentState);
      return null;
    }

    if (paidAmount > total + 0.005) {
      _fail(AppStrings.purchasesPaidTooBig, currentState);
      return null;
    }

    _saving = true;
    emit(PurchaseLoading());

    final now = DateTime.now();

    final numberResult = await repository.nextNumber(now);
    final invoiceNumber =
        numberResult.dataOrNull ?? DateFormat('yyyyMMdd-HHmmss').format(now);

    final invoice = PurchaseInvoice(
      invoiceNumber: invoiceNumber,
      supplierId: supplierId,
      date: now,
      total: total,
      discount: discount,
      paidAmount: paidAmount,
      items: currentState.items,
    );

    final result = await repository.create(invoice);

    if (result.isSuccess) {
      await productsCubit.loadProducts();

      _saving = false;
      emit(PurchaseLoaded());

      return invoice;
    }

    _saving = false;
    _fail(
      result.errorOrNull ?? AppStrings.purchasesSaveFailed,
      currentState,
    );

    return null;
  }
}
