import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(num amount, {String currency = 'TZS'}) {
    final symbol = currency == 'TZS' ? 'TSh ' : '$currency ';
    return NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 0,
      locale: 'en_US',
    ).format(amount);
  }

  static String formatCompact(num amount, {String currency = 'TZS'}) {
    final symbol = currency == 'TZS' ? 'TSh ' : '$currency ';
    return NumberFormat.compactCurrency(
      symbol: symbol,
      decimalDigits: 0,
      locale: 'en_US',
    ).format(amount);
  }
}
