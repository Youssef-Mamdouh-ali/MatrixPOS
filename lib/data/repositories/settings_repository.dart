import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../daos/settings_dao.dart';
import '../database/app_database.dart';

class SettingsRepository {
  final SettingsDao _dao;

  SettingsRepository({SettingsDao? dao})
      : _dao = dao ?? AppDatabase.instance.settings;

  Future<Result<String?>> get(String key) => guard(
        () => _dao.get(key),
    message: AppStrings.settingsLoadFailed,
  );

  Future<Result<void>> set(String key, String value) => guard(
        () async {
      await _dao.set(key, value);
    },
    message: AppStrings.settingsSaveFailed,
  );
}