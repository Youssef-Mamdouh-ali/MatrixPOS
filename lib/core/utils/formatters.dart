import 'package:intl/intl.dart';

import '../constants/app_strings.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'ar_EG',
    symbol: AppStrings.currency,
    decimalDigits: 2,
  );

  static final NumberFormat _number = NumberFormat('#,##0.00', 'en_US');

  static String currency(num value) => _currency.format(value);

  static String number(num value) => _number.format(value);

  static String money(num value) => '${number(value)} ${AppStrings.currency}';

  static String date(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

  static NumberFormat get currencyFormat => _currency;
}
