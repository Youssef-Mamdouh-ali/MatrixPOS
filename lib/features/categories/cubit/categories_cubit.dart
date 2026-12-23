import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/category.dart';
import '../../../data/repositories/category_repository.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoryRepository _repository;

  CategoriesCubit({
    required CategoryRepository repository,
  })  : _repository = repository,
        super(const CategoriesInitial()) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    emit(const CategoriesLoading());

    final result = await _repository.getAll();

    if (result.isSuccess) {
      emit(
        CategoriesLoaded(
          categories: result.dataOrNull ?? [],
        ),
      );
    } else {
      emit(
        CategoriesError(
          result.errorOrNull ?? AppStrings.categoriesLoadFailed,
        ),
      );
    }
  }

  Future<bool> saveCategory(Category category) async {
    final result = category.id == null
        ? await _repository.add(category)
        : await _repository.update(category);

    if (result.isFailure) {
      emit(
        CategoriesError(
          result.errorOrNull ?? AppStrings.categoriesSaveFailed,
        ),
      );

      return false;
    }

    await loadCategories();

    return true;
  }

  Future<bool> deleteCategory(int id) async {
    final result = await _repository.delete(id);

    if (result.isFailure) {
      emit(
        CategoriesError(
          result.errorOrNull ?? AppStrings.categoriesDeleteFailed,
        ),
      );

      return false;
    }

    await loadCategories();

    return true;
  }
}
