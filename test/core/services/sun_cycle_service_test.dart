import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/services/sun_cycle_service.dart';

void main() {
  group('SunCycleService.estimateSunTimesForDate', () {
    test('returns earlier sunrise and later sunset in summer than winter', () {
      final SunTimes summer = SunCycleService.estimateSunTimesForDate(DateTime(2026, 6, 21));
      final SunTimes winter = SunCycleService.estimateSunTimesForDate(DateTime(2026, 12, 21));

      expect(summer.sunrise.hour, lessThan(winter.sunrise.hour));
      expect(summer.sunset.hour, greaterThan(winter.sunset.hour));
      expect(summer.sunset.isAfter(summer.sunrise), isTrue);
      expect(winter.sunset.isAfter(winter.sunrise), isTrue);
    });
  });
}
