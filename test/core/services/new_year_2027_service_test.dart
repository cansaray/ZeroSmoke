import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';

void main() {
  group('NewYear2027Service.calculate2028Projection', () {
    test('calculates exact 1-year Turkey 130 TRY/pack projection for 1 pack/day', () {
      final Projection2028 proj = NewYear2027Service.calculate2028Projection(
        dailyPacks: 1.0,
        packPriceTry: 130.0,
      );

      expect(proj.yearlyMoneyTry, closeTo(47450.0, 0.01));
      expect(proj.yearlyCigarettes, 7300);
      expect(proj.tarGramsAvoided, 146);
      expect(proj.lifeRegainedDays, closeTo(55.76, 0.1));
      expect(proj.cleanAirLiters, 3650);
    });

    test('scales linearly for 2 packs/day', () {
      final Projection2028 proj = NewYear2027Service.calculate2028Projection(
        dailyPacks: 2.0,
        packPriceTry: 130.0,
      );

      expect(proj.yearlyMoneyTry, closeTo(94900.0, 0.01));
      expect(proj.yearlyCigarettes, 14600);
    });
  });

  group('NewYear2027Service calendar windows', () {
    test('isInCalendarWindow covers Dec 31 08:00 to Jan 2 00:00 (exclusive)', () {
      expect(NewYear2027Service.isInCalendarWindow(DateTime(2026, 12, 31, 7, 59)), isFalse);
      expect(NewYear2027Service.isInCalendarWindow(DateTime(2026, 12, 31, 8, 0)), isTrue);
      expect(NewYear2027Service.isInCalendarWindow(DateTime(2027, 1, 1, 12, 0)), isTrue);
      expect(NewYear2027Service.isInCalendarWindow(DateTime(2027, 1, 1, 23, 59, 59)), isTrue);
      expect(NewYear2027Service.isInCalendarWindow(DateTime(2027, 1, 2, 0, 0)), isFalse);
    });

    test('isNewYearDay2027 covers Jan 1 00:00 to Jan 2 00:00 (exclusive)', () {
      expect(NewYear2027Service.isNewYearDay2027(DateTime(2026, 12, 31, 23, 59, 59)), isFalse);
      expect(NewYear2027Service.isNewYearDay2027(DateTime(2027, 1, 1, 0, 0)), isTrue);
      expect(NewYear2027Service.isNewYearDay2027(DateTime(2027, 1, 1, 18, 30)), isTrue);
      expect(NewYear2027Service.isNewYearDay2027(DateTime(2027, 1, 2, 0, 0)), isFalse);
    });
  });
}
