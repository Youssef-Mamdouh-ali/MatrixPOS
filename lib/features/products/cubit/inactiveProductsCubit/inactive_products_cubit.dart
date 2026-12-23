import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/data/models/product.dart';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../../data/repositories/product_repository.dart';

part 'inactive_products_state.dart';

class InactiveProductsCubit extends Cubit<InactiveProductsState> {
  final ProductRepository _repository;

  InactiveProductsCubit({
    required ProductRepository repository,
  })  : _repository = repository,
        super(InactiveProductsInitial()) {
    loadInactiveProducts();
  }

  Future<void> loadInactiveProducts() async {
    emit(InactiveProductsLoading());

    final result = await _repository.getInactiveProducts();

    if (result.isSuccess) {
      emit(
        InactiveProductsLoaded(
          products: result.dataOrNull ?? [],
        ),
      );
    } else {
      emit(
        InactiveProductsError(
          result.errorOrNull ?? AppStrings.inactiveLoadFailed,
        ),
      );
    }
  }

  Future<bool> restoreProduct(int id) async {
    final result = await _repository.restoreProduct(id);

    if (result.isFailure) {
      emit(
        InactiveProductsError(
          result.errorOrNull ?? AppStrings.inactiveRestoreFailed,
        ),
      );

      return false;
    }

    await loadInactiveProducts();

    return true;
  }
}
