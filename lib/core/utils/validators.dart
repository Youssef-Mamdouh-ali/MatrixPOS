import 'package:MatrixPOS/core/constants/app_strings.dart';

import '../constants/app_config.dart';

class Validators {
  Validators._();

  static String? required(String? value,
      {String message = AppStrings.required}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? productName(String? value) {
    return required(value, message: AppStrings.valProductNameRequired);
  }

  static String? barcode(String? value) {
    return required(value, message: AppStrings.valBarcodeRequired);
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.required;
    final parsed = double.tryParse(value);
    if (parsed == null) return AppStrings.invalidNumber;
    if (parsed < 0) return AppStrings.valPriceNegative;
    return null;
  }

  static String? quantity(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.required;
    final parsed = int.tryParse(value);
    if (parsed == null) return AppStrings.valIntRequired;
    if (parsed < 0 && !AppConfig.allowNegativeStock) {
      return AppStrings.valQuantityNegative;
    }
    return null;
  }

  static String? optionalNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (double.tryParse(value) == null) return AppStrings.invalidNumber;
    return null;
  }
}
