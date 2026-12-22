import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/services/health_calculation_service.dart';

void main() {
  group('HealthCalculationService', () {
    group('calculatePackYears', () {
      test('returns 0 when daily cigarettes or years smoked is zero or negative', () {
        expect(HealthCalculationService.calculatePackYears(dailyCigarettes: 0, yearsSmoked: 5), 0.0);
        expect(HealthCalculationService.calculatePackYears(dailyCigarettes: 20, yearsSmoked: 0), 0.0);
        expect(HealthCalculationService.calculatePackYears(dailyCigarettes: -5, yearsSmoked: 3), 0.0);
      });

      test('calculates pack-years accurately and clamps to 100', () {
        expect(HealthCalculationService.calculatePackYears(dailyCigarettes: 20, yearsSmoked: 5), 5.0);
        expect(HealthCalculationService.calculatePackYears(dailyCigarettes: 10, yearsSmoked: 10), 5.0);
        expect(HealthCalculationService.calculatePackYears(dailyCigarettes: 100, yearsSmoked: 50), 100.0);
      });
    });

    group('getExposureCategory', () {
      test('categorizes exposure levels across all boundaries', () {
        expect(HealthCalculationService.getExposureCategory(0), 'Minimum Risk');
        expect(HealthCalculationService.getExposureCategory(1.5), 'Hafif Maruziyet');
        expect(HealthCalculationService.getExposureCategory(5.0), 'Orta Maruziyet');
        expect(HealthCalculationService.getExposureCategory(15.0), 'Yüksek Maruziyet');
        expect(HealthCalculationService.getExposureCategory(30.0), 'Ciddi Kronik Maruziyet');
      });
    });

    group('getRecoveryFactor', () {
      test('returns 1.0 for low pack-years and scales monotonically up to cap', () {
        expect(HealthCalculationService.getRecoveryFactor(0.0), 1.0);
        expect(HealthCalculationService.getRecoveryFactor(2.0), 1.0);
        expect(HealthCalculationService.getRecoveryFactor(10.0), closeTo(1.16, 0.0001));
        expect(HealthCalculationService.getRecoveryFactor(25.0), closeTo(1.385, 0.0001));
        expect(HealthCalculationService.getRecoveryFactor(100.0), closeTo(1.785, 0.0001));
      });
    });

    group('getAdjustedProgress', () {
      test('returns 1.0 when base milestone duration is zero or negative', () {
        expect(
          HealthCalculationService.getAdjustedProgress(
            quitDuration: Duration.zero,
            baseMilestoneDuration: Duration.zero,
            packYears: 5.0,
          ),
          1.0,
        );
      });

      test('scales progress by recovery factor and clamps between 0 and 1', () {
        final double progressLow = HealthCalculationService.getAdjustedProgress(
          quitDuration: const Duration(hours: 12),
          baseMilestoneDuration: const Duration(hours: 24),
          packYears: 1.0,
        );
        expect(progressLow, closeTo(0.5, 0.0001));

        final double progressHighExposure = HealthCalculationService.getAdjustedProgress(
          quitDuration: const Duration(hours: 12),
          baseMilestoneDuration: const Duration(hours: 24),
          packYears: 25.0,
        );
        expect(progressHighExposure, lessThan(progressLow));

        final double capped = HealthCalculationService.getAdjustedProgress(
          quitDuration: const Duration(days: 10),
          baseMilestoneDuration: const Duration(hours: 24),
          packYears: 10.0,
        );
        expect(capped, 1.0);
      });
    });
  });
}
