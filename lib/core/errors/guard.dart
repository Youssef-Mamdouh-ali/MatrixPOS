import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../constants/app_strings.dart';
import 'error_logger.dart';
import 'failure.dart';
import 'result.dart';

Future<Result<T>> guard<T>(
    Future<T> Function() action, {
      required String message,
      String? duplicateMessage,
    }) async {
  try {
    return Result.success(await action());
  } on Failure catch (failure) {
    return Result.failure(failure);
  } on DatabaseException catch (e, st) {
    if (e.isUniqueConstraintError()) {
      return Result.failure(
        DuplicateFailure(duplicateMessage ?? AppStrings.errDuplicate),
      );
    }
    ErrorLogger.log(e, stack: st, context: message);
    return Result.failure(DatabaseFailure(message));
  } catch (e, st) {
    ErrorLogger.log(e, stack: st, context: message);
    return Result.failure(UnexpectedFailure(message));
  }
}