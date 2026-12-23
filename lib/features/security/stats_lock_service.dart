import 'dart:io';

import '../../core/errors/result.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/settings_repository.dart';

class StatsLockService {
  final SettingsRepository _settings;

  StatsLockService({SettingsRepository? settings})
      : _settings = settings ?? SettingsRepository();

  static const _key = 'stats_pin_hash';
  static const _cashierKey = 'app_pin_hash';

  static const _resetFile = '${AppDatabase.databaseDirectory}\\reset_pin.txt';

  Future<bool?> hasPin() async {
    final reset = File(_resetFile);
    if (await reset.exists()) {
      final cleared = await _settings.set(_key, '');
      if (cleared.isFailure) return null;
      final clearedCashier = await _settings.set(_cashierKey, '');
      if (clearedCashier.isFailure) return null;
      await reset.delete();
      return false;
    }

    final result = await _settings.get(_key);
    if (result.isFailure) return null;
    return (result.dataOrNull ?? '').isNotEmpty;
  }

  Future<bool> verify(String pin) async {
    final result = await _settings.get(_key);
    return result.isSuccess && result.dataOrNull == _hash(pin);
  }

  Future<Result<void>> save(String pin) => _settings.set(_key, _hash(pin));

  Future<bool> canOpenApp(String pin) async =>
      await verify(pin) || await isCashierPin(pin);

  Future<bool> isCashierPin(String pin) async {
    final result = await _settings.get(_cashierKey);
    return result.isSuccess && result.dataOrNull == _hash(pin);
  }

  Future<bool> hasCashierPin() async {
    final result = await _settings.get(_cashierKey);
    return result.isSuccess && (result.dataOrNull ?? '').isNotEmpty;
  }

  Future<Result<void>> saveCashier(String pin) =>
      _settings.set(_cashierKey, _hash(pin));

  Future<Result<void>> removeCashier() => _settings.set(_cashierKey, '');

  String _hash(String pin) {
    var hash = 0xcbf29ce484222325;
    for (final unit in 'matrix-pos:$pin'.codeUnits) {
      hash = (hash ^ unit) * 0x100000001b3;
    }
    return hash.toRadixString(16);
  }
}
