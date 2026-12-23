import 'dart:io';

import 'package:MatrixPOS/core/errors/failure.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseBackup {
  DatabaseBackup._();

  static const int maxBackups = 10;

  static Future<void> backupIfUpgradeNeeded({
    required String dbPath,
    required int targetVersion,
  }) async {
    final dbFile = File(dbPath);

    if (!await dbFile.exists()) return;

    final currentVersion = await _readVersion(dbPath);

    if (currentVersion >= targetVersion) return;

    final backupDir = Directory(join(dbFile.parent.path, 'Backups'));
    await backupDir.create(recursive: true);

    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;

    final backupPath = join(
      backupDir.path,
      'MatrixPOS_v${currentVersion}_$stamp.db',
    );

    await dbFile.copy(backupPath);

    final copied = File(backupPath);
    if (!await copied.exists() ||
        await copied.length() != await dbFile.length()) {
      throw const BackupFailure();    }

    await _cleanOldBackups(backupDir);
  }

  static Future<int> _readVersion(String path) async {
    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(readOnly: true),
    );

    try {
      return await db.getVersion();
    } finally {
      await db.close();
    }
  }

  static Future<void> _cleanOldBackups(Directory dir) async {
    final files = await dir
        .list()
        .where((e) => e is File && e.path.endsWith('.db'))
        .cast<File>()
        .toList();

    if (files.length <= maxBackups) return;

    files.sort(
          (a, b) => a.statSync().modified.compareTo(b.statSync().modified),
    );

    for (final file in files.take(files.length - maxBackups)) {
      await file.delete();
    }
  }
}