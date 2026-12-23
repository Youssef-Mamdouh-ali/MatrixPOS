import 'dart:async';
import 'dart:io';

import 'package:path/path.dart';

import '../../core/errors/error_logger.dart';
import 'app_database.dart';

class DailyBackup {
  DailyBackup._();

  static final DailyBackup instance = DailyBackup._();

  static const int _keep = 14;

  Timer? _timer;
  bool _running = false;

  void start() {
    if (_timer != null) return;
    unawaited(_run());
    _timer = Timer.periodic(const Duration(hours: 1), (_) => _run());
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;

    try {
      final directory = Directory(
        join(AppDatabase.databaseDirectory, 'Backups', 'Daily'),
      );
      await directory.create(recursive: true);

      final day = DateTime.now().toIso8601String().substring(0, 10);
      final target = File(join(directory.path, 'MatrixPOS_$day.db'));
      if (await target.exists()) return;

      final temp = File('${target.path}.tmp');
      if (await temp.exists()) await temp.delete();

      final db = await AppDatabase.instance.database;
      await db.execute('VACUUM INTO ?', [temp.path]);
      await temp.rename(target.path);

      await _deleteOld(directory);
    } catch (e, st) {
      ErrorLogger.log(e, stack: st, context: 'DailyBackup');
    } finally {
      _running = false;
    }
  }

  Future<void> _deleteOld(Directory directory) async {
    final files = await directory
        .list()
        .where((e) => e is File && e.path.endsWith('.db'))
        .cast<File>()
        .toList();

    files.sort((a, b) => a.path.compareTo(b.path));

    for (var i = 0; i < files.length - _keep; i++) {
      await files[i].delete();
    }
  }
}
