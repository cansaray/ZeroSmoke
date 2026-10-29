import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized Global Currency & Number Formatter Utility
class CurrencyFormatter {
  static String activeSymbol = '₺';

  /// Initializes active currency symbol from SharedPreferences:
  static Future<void> initSymbol([String? defaultFallback]) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? savedSymbol = prefs.getString('user_currency_symbol');
      if (savedSymbol != null && savedSymbol.isNotEmpty) {
        activeSymbol = savedSymbol;
      } else if (defaultFallback != null) {
        activeSymbol = defaultFallback;
      } else {
        final String activeLocale = Intl.defaultLocale ?? 'tr';
        activeSymbol = activeLocale == 'en' ? '\$' : '₺';
      }
    } catch (_) {}
  }

  /// Updates and persists the active currency symbol:
  static Future<void> updateSymbol(String newSymbol) async {
    activeSymbol = newSymbol;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_currency_symbol', newSymbol);
    } catch (_) {}
  }

  /// Formats currency with dynamic locale standards (using Intl.defaultLocale):
  static String format(double amount, {String? symbol, int decimals = 2, String? locale}) {
    final String activeLocale = locale ?? Intl.defaultLocale ?? 'tr';
    final String sym = symbol ?? activeSymbol;
    final NumberFormat formatter = NumberFormat.currency(
      locale: activeLocale,
      symbol: '',
      decimalDigits: decimals,
    );
    final String formattedStr = formatter.format(amount).trim();
    return sym.isNotEmpty ? '$formattedStr $sym' : formattedStr;
  }

  /// Formats integer numbers with dynamic thousand separators:
  static String formatInteger(num number, {String suffix = '', String? locale}) {
    final String activeLocale = locale ?? Intl.defaultLocale ?? 'tr';
    final NumberFormat formatter = NumberFormat('#,##0', activeLocale);
    final String formattedStr = formatter.format(number);
    return suffix.isNotEmpty ? '$formattedStr $suffix' : formattedStr;
  }
}
