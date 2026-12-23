import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/constants/app_info.dart';
import 'core/di/injection.dart';
import 'core/errors/error_logger.dart';
import 'data/database/daily_backup.dart';
import 'data/repositories/settings_repository.dart';
import 'services/printing/printer_service.dart';

Future<void> main() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      _setupErrorHandlers();

      await AppInfo.load();
      setupDependencies();
      await PrinterService.instance.loadSettings(getIt<SettingsRepository>());

      runApp(const MatrixPOS());
      DailyBackup.instance.start();
    },
    (error, stack) =>
        ErrorLogger.log(error, stack: stack, context: 'runZonedGuarded'),
  );
}

void _setupErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    ErrorLogger.log(
      details.exception,
      stack: details.stack,
      context: 'FlutterError',
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    ErrorLogger.log(error, stack: stack, context: 'PlatformDispatcher');
    return true;
  };
}
