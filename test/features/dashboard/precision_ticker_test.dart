import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/providers/lifecycle_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/ticker_provider.dart';

void main() {
  group('PrecisionTickerNotifier', () {
    test('returns all zeros when startDate is in the future', () {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          appLifecycleProvider.overrideWith((Ref ref) => AppLifecycleState.paused),
        ],
      );
      addTearDown(container.dispose);

      final DateTime futureDate = DateTime.now().add(const Duration(hours: 2));
      final TickerState state = container.read(precisionTickerNotifierProvider(futureDate));

      expect(state.years, 0);
      expect(state.months, 0);
      expect(state.weeks, 0);
      expect(state.days, 0);
      expect(state.hours, 0);
      expect(state.minutes, 0);
      expect(state.seconds, 0);
      expect(state.showYears, isFalse);
      expect(state.showDays, isFalse);
    });

    test('computes elapsed days, hours, minutes and visibility flags accurately', () {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          appLifecycleProvider.overrideWith((Ref ref) => AppLifecycleState.paused),
        ],
      );
      addTearDown(container.dispose);

      final DateTime startDate = DateTime.now().subtract(
        const Duration(days: 40, hours: 3, minutes: 15, seconds: 10),
      );
      final TickerState state = container.read(precisionTickerNotifierProvider(startDate));

      expect(state.years, 0);
      expect(state.months, 1);
      expect(state.weeks, 1);
      expect(state.days, 40);
      expect(state.hours, 3);
      expect(state.minutes, 15);
      expect(state.showYears, isFalse);
      expect(state.showMonths, isTrue);
      expect(state.showWeeks, isTrue);
      expect(state.showDays, isTrue);
      expect(state.monthsHighlighted, isTrue);
      expect(state.daysHighlighted, isFalse);
    });
  });
}
