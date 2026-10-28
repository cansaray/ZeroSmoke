import 'package:intl/intl.dart';

/// Centralized Global Currency & Number Formatter Utility
class CurrencyFormatter {
  /// Formats currency with dynamic locale standards (using Intl.defaultLocale):
  static String format(double amount, {String symbol = '₺', int decimals = 2, String? locale}) {
    final String activeLocale = locale ?? Intl.defaultLocale ?? 'tr';
    final NumberFormat formatter = NumberFormat.currency(
      locale: activeLocale,
      symbol: '',
      decimalDigits: decimals,
    );
    final String formattedStr = formatter.format(amount).trim();
    return symbol.isNotEmpty ? '$formattedStr $symbol' : formattedStr;
  }

  /// Formats integer numbers with dynamic thousand separators:
  static String formatInteger(num number, {String suffix = '', String? locale}) {
    final String activeLocale = locale ?? Intl.defaultLocale ?? 'tr';
    final NumberFormat formatter = NumberFormat('#,##0', activeLocale);
    final String formattedStr = formatter.format(number);
    return suffix.isNotEmpty ? '$formattedStr $suffix' : formattedStr;
  }
}
