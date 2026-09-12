import 'package:intl/intl.dart';

/// Centralized Global Currency & Number Formatter Utility
class CurrencyFormatter {
  /// Formats currency with tr_TR locale standards:
  /// - Thousand separator: dot (.)
  /// - Decimal separator: comma (,)
  /// - Currency symbol on the right (e.g. "1.250,50 ₺" or "474.500 ₺")
  static String format(double amount, {String symbol = '₺', int decimals = 2}) {
    final NumberFormat formatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '',
      decimalDigits: decimals,
    );
    final String formattedStr = formatter.format(amount).trim();
    return symbol.isNotEmpty ? '$formattedStr $symbol' : formattedStr;
  }

  /// Formats integer numbers with tr_TR thousand separators (e.g. "1.250 Adet").
  static String formatInteger(num number, {String suffix = ''}) {
    final NumberFormat formatter = NumberFormat('#,##0', 'tr_TR');
    final String formattedStr = formatter.format(number);
    return suffix.isNotEmpty ? '$formattedStr $suffix' : formattedStr;
  }
}
