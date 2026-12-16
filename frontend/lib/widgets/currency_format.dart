import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String format(double amount) => _currency.format(amount);

  static String formatSigned(double amount, String type) {
    final prefix = type == 'income' ? '+' : '-';
    return '$prefix${_currency.format(amount.abs())}';
  }
}
