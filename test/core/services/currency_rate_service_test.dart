import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/services/currency_rate_service.dart';

void main() {
  group('CurrencyRateService', () {
    test('returns original amount for TRY regardless of casing', () {
      expect(CurrencyRateService.convertFromTry(150.0, 'TRY'), 150.0);
      expect(CurrencyRateService.convertFromTry(150.0, 'try'), 150.0);
    });

    test('converts TRY using default cached rates for supported currencies', () {
      final double usd = CurrencyRateService.convertFromTry(100.0, 'USD');
      expect(usd, closeTo(100.0 * CurrencyRates.defaults.usdRate, 0.0001));

      final double eur = CurrencyRateService.convertFromTry(100.0, 'eur');
      expect(eur, closeTo(100.0 * CurrencyRates.defaults.eurRate, 0.0001));
    });

    test('falls back to 1.0 multiplier for unknown currency code', () {
      expect(CurrencyRateService.convertFromTry(250.0, 'UNKNOWN_CCY'), 250.0);
    });
  });
}
