import '../constants/app_strings.dart';

sealed class Failure implements Exception {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = AppStrings.errDatabase]);
}

final class DuplicateFailure extends Failure {
  const DuplicateFailure([super.message = AppStrings.errDuplicate]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = AppStrings.errNotFound]);
}

final class InsufficientStockFailure extends Failure {
  final String productName;

  InsufficientStockFailure(this.productName)
      : super(AppStrings.errInsufficientStock(productName));
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class PrinterFailure extends Failure {
  const PrinterFailure(super.message);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = AppStrings.errUnexpected]);
}


final class BackupFailure extends Failure {
  const BackupFailure([super.message = AppStrings.errBackup]);
}