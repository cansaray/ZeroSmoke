import 'dart:async';
import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zero_smoke/core/providers/lifecycle_provider.dart';
import 'package:zero_smoke/core/services/haptic_service.dart';
import 'package:zero_smoke/core/extensions/int_extensions.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/celebration_provider.dart';

part 'ticker_provider.g.dart';
part 'ticker_provider.freezed.dart';

@freezed
class TickerState with _$TickerState {
  const factory TickerState({
    required int years,
    required int months,
    required int weeks,
    required int days,
    required int hours,
    required int minutes,
    required int seconds,

    // Pre-formatted strings for optimization
    required String yearsStr,
    required String monthsStr,
    required String weeksStr,
    required String daysStr,
    required String hoursStr,
    required String minutesStr,
    required String secondsStr,

    // UI Visibility Flags
    required bool showYears,
    required bool showMonths,
    required bool showWeeks,
    required bool showDays,
    required bool showHours,
    required bool showMinutes,

    // Semantic Highlighting
    required bool yearsHighlighted,
    required bool monthsHighlighted,
    required bool weeksHighlighted,
    required bool daysHighlighted,
    required bool hoursHighlighted,
    required bool minutesHighlighted,
    required bool secondsHighlighted,
  }) = _TickerState;
}

@riverpod
class PrecisionTickerNotifier extends _$PrecisionTickerNotifier {
  StreamSubscription? _subscription;
  int _prevMinutes = -1;
  int _prevDays = -1;

  @override
  TickerState build(DateTime startDate) {
    ref.onDispose(() => _subscription?.cancel());

    // Lifecycle monitoring
    ref.listen(appLifecycleProvider, (AppLifecycleState? previous, AppLifecycleState next) {
      if (next == AppLifecycleState.resumed) {
        _startTicker(startDate);
      } else {
        _subscription?.cancel();
      }
    });
    
    final AppLifecycleState currentLifecycle = ref.read(appLifecycleProvider);
    if (currentLifecycle == AppLifecycleState.resumed) {
      _startTicker(startDate);
    }
    
    return _calculateState(startDate);
  }

  void _startTicker(DateTime startDate) {
    _subscription?.cancel();
    _subscription = Stream.periodic(const Duration(milliseconds: 200))
        .map((_) => _calculateState(startDate))
        .distinct()
        .listen(
      (TickerState newState) {
        state = newState;
        _checkHaptics();
      },
      onError: (Object error) {
        // Handled stream error during long open sessions
      },
    );
  }

  TickerState _calculateState(DateTime startDate) {
    final DateTime now = DateTime.now();
    final Duration duration = now.difference(startDate);

    int years = now.year - startDate.year;
    int months = now.month - startDate.month;
    int days = now.day - startDate.day;

    if (days < 0) {
      months--;
      final DateTime prevMonth = DateTime(now.year, now.month, 0);
      days += prevMonth.day;
    }
    if (months < 0) {
      years--;
      months += 12;
    }

    final int weeks = days ~/ 7;
    final int remainingDays = days % 7;
    final int hours = duration.inHours % 24;
    final int minutes = duration.inMinutes % 60;
    final int seconds = duration.inSeconds % 60;

    final bool topEmpty = years <= 0 && months <= 0 && weeks <= 0 && remainingDays <= 0;

    return TickerState(
      years: years,
      months: months,
      weeks: weeks,
      days: remainingDays,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      yearsStr: years.padTwo,
      monthsStr: months.padTwo,
      weeksStr: weeks.padTwo,
      daysStr: remainingDays.padTwo,
      hoursStr: hours.padTwo,
      minutesStr: minutes.padTwo,
      secondsStr: seconds.padTwo,
      showYears: years > 0,
      showMonths: months > 0,
      showWeeks: weeks > 0,
      showDays: remainingDays > 0,
      showHours: hours > 0,
      showMinutes: minutes > 0,
      yearsHighlighted: years > 0,
      monthsHighlighted: years <= 0 && months > 0,
      weeksHighlighted: years <= 0 && months <= 0 && weeks > 0,
      daysHighlighted: years <= 0 && months <= 0 && weeks <= 0 && remainingDays > 0,
      hoursHighlighted: topEmpty && hours > 0,
      minutesHighlighted: topEmpty && hours <= 0 && minutes > 0,
      secondsHighlighted: topEmpty && hours <= 0 && minutes <= 0,
    );
  }

  void _checkHaptics() {
    final IHapticService haptic = ref.read(hapticServiceProvider);
    
    // Minute change haptic
    if (_prevMinutes != -1 && state.minutes != _prevMinutes) {
      haptic.lightImpact();
    }
    _prevMinutes = state.minutes;

    // Milestone haptic (Day/Week changes)
    if (_prevDays != -1 && (state.days != _prevDays)) {
      final int totalDays = state.years * 365 + state.months * 30 + state.weeks * 7 + state.days;
      
      // Major milestones
      if (totalDays == 7 || totalDays == 30 || totalDays == 365) {
        haptic.milestoneCelebration();
        ref.read(celebrationProvider).play();
      } else {
        haptic.milestoneCelebration(isMajor: false);
      }
    }
    _prevDays = state.days;
  }
}
