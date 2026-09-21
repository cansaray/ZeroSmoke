import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/clock_theme_type.dart';
import '../providers/clock_theme_provider.dart';
import '../controllers/theme_color_controller.dart';
import 'painters/breathing_pulse_painter.dart';
import 'painters/neon_comet_painter.dart';
import 'painters/sci_fi_minimal_painter.dart';
import 'painters/tactical_dash_painter.dart';

/// The main circular timer/clock widget that listens to [ClockThemeProvider]
/// and renders the corresponding active [CustomPainter].
///
/// Handles [AnimationController] efficiently for continuous smooth updates
/// without triggering full widget subtree rebuilds.
class DynamicClockWidget extends ConsumerStatefulWidget {
  final double width;
  final double height;
  final Widget? centerChild;
  final DateTime? customTime;
  final bool isAODMode;

  const DynamicClockWidget({
    super.key,
    this.width = 280.0,
    this.height = 280.0,
    this.centerChild,
    this.customTime,
    this.isAODMode = false,
  });

  @override
  ConsumerState<DynamicClockWidget> createState() => _DynamicClockWidgetState();
}

class _DynamicClockWidgetState extends ConsumerState<DynamicClockWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _tickerController;
  Timer? _periodicTimer;

  @override
  void initState() {
    super.initState();
    // Animation controller running continuously for sub-second smooth ticks & pulse effects
    _tickerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    // Secondary timer to ensure state refreshes every second if custom time isn't supplied
    _periodicTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tickerController.dispose();
    _periodicTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch Riverpod clock theme provider directly
    final themeProvider = ref.watch(clockThemeProvider);
    final currentTheme = themeProvider.currentTheme;

    // Watch dynamic colors
    final themeColors = ref.watch(themeColorProvider);

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // 1. RepaintBoundary isolates canvas redrawing to prevent frame drops
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _tickerController,
              builder: (BuildContext context, Widget? child) {
                final now = widget.customTime ?? DateTime.now();
                final millis = now.millisecond / 1000.0;

                final secondsProgress = (now.second + millis) / 60.0;
                final minutesProgress = (now.minute + secondsProgress) / 60.0;
                final hoursProgress = (now.hour + minutesProgress) / 24.0;

                final pulseValue = _tickerController.value;

                return CustomPaint(
                  size: Size(widget.width, widget.height),
                  painter: _buildPainter(
                    theme: currentTheme,
                    themeColors: themeColors,
                    hoursProgress: hoursProgress,
                    minutesProgress: minutesProgress,
                    secondsProgress: secondsProgress,
                    pulseValue: pulseValue,
                  ),
                );
              },
            ),
          ),

          // 2. Central overlay content (e.g., Digital time display or stat metrics)
          if (widget.centerChild != null)
            Center(
              child: widget.centerChild!,
            ),
        ],
      ),
    );
  }

  /// Selects and constructs the appropriate [CustomPainter] based on selected theme.
  CustomPainter _buildPainter({
    required ClockThemeType theme,
    required ThemeColorController themeColors,
    required double hoursProgress,
    required double minutesProgress,
    required double secondsProgress,
    required double pulseValue,
  }) {
    switch (theme) {
      case ClockThemeType.neonComet:
        return NeonCometPainter(
          hoursProgress: hoursProgress,
          minutesProgress: minutesProgress,
          secondsProgress: secondsProgress,
          pulseValue: pulseValue,
          secondsColor: themeColors.secondTailColor,
          hoursColor: themeColors.clockLineColor,
          minutesColor: themeColors.minuteArrowColor,
          is24HourFormat: themeColors.is24HourFormat,
          isAODMode: widget.isAODMode,
        );

      case ClockThemeType.tacticalDash:
        return TacticalDashPainter(
          hoursProgress: hoursProgress,
          minutesProgress: minutesProgress,
          secondsProgress: secondsProgress,
          pulseValue: pulseValue,
          activeColor: themeColors.secondTailColor,
          hourColor: themeColors.clockLineColor,
          minuteColor: themeColors.minuteArrowColor,
          is24HourFormat: themeColors.is24HourFormat,
          isAODMode: widget.isAODMode,
        );

      case ClockThemeType.sciFiMinimal:
        return SciFiMinimalPainter(
          hoursProgress: hoursProgress,
          minutesProgress: minutesProgress,
          secondsProgress: secondsProgress,
          pulseValue: pulseValue,
          secondsColor: themeColors.secondTailColor,
          hoursColor: themeColors.clockLineColor,
          minutesColor: themeColors.minuteArrowColor,
          is24HourFormat: themeColors.is24HourFormat,
          isAODMode: widget.isAODMode,
        );

      case ClockThemeType.breathingPulse:
        return BreathingPulsePainter(
          pulseValue: pulseValue,
          secondsProgress: secondsProgress,
          minutesProgress: minutesProgress,
          hoursProgress: hoursProgress,
          clockLineColor: themeColors.clockLineColor,
          secondTailColor: themeColors.secondTailColor,
          minuteArrowColor: themeColors.minuteArrowColor,
          innerTextColor: themeColors.innerTextColor,
          is24HourFormat: themeColors.is24HourFormat,
          isAODMode: widget.isAODMode,
        );
    }
  }
}

/// An InheritedWidget to make [ClockThemeProvider] accessible across theme subtrees
/// if standard Provider architecture or InheritedNotifier is used.
class ClockThemeInherited extends InheritedNotifier<ClockThemeProvider> {
  final ClockThemeProvider provider;

  const ClockThemeInherited({
    super.key,
    required this.provider,
    required super.child,
  }) : super(notifier: provider);

  static ClockThemeProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ClockThemeInherited>()?.provider;
  }
}
