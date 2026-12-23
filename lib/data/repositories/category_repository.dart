import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../daos/category_dao.dart';
import '../database/app_database.dart';
import '../models/category.dart';

class CategoryRepository {
  final CategoryDao _dao;

  CategoryRepository({CategoryDao? dao})
      : _dao = dao ?? AppDatabase.instance.categories;

  Future<Result<List<Category>>> getAll() =>
      guard(_dao.getAll, message: AppStrings.categoriesLoadFailed);

  Future<Result<void>> add(Category category) => guard(
        () async {
      await _dao.insert(category);
    },
    message: AppStrings.categoriesSaveFailed,
    duplicateMessage: AppStrings.categoryDuplicate,
  );

  Future<Result<void>> update(Category category) => guard(
        () async {
      await _dao.update(category);
    },
    message: AppStrings.categoriesSaveFailed,
    duplicateMessage: AppStrings.categoryDuplicate,
  );

  Future<Result<void>> delete(int id) => guard(
        () async {
      await _dao.delete(id);
    },
    message: AppStrings.categoriesDeleteFailed,
  );
}