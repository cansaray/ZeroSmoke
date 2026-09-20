import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design variants for the Smoke-Free Timer display inside the circular HUD.
enum TimerDisplayVariant {
  /// Proposal 1: Glass Matrix
  /// Prominent hero metric (Yıl/Ay/Hafta) in center pure white bold,
  /// with lower metrics (Hafta/Gün/Saat/Dk/Sn) in a clean translucent glass wrap matrix.
  glassMatrix,

  /// Proposal 2: Radial Minimalist Matrix
  /// Stacked Rajdhani bold numbers with uppercase cyan unit labels,
  /// and sub-metrics arranged in a symmetric dot-divided horizontal row matrix.
  radialMinimal,
}

class SmokeFreeTimerWidget extends StatelessWidget {
  final DateTime startDate;
  final Duration liveDuration;
  final Color primaryColor;
  final TimerDisplayVariant variant;

  const SmokeFreeTimerWidget({
    super.key,
    required this.startDate,
    required this.liveDuration,
    this.primaryColor = const Color(0xFF00D4FF),
    this.variant = TimerDisplayVariant.glassMatrix,
  });

  @override
  Widget build(BuildContext context) {
    final TimeBreakdown breakdown = TimeBreakdown.calculate(startDate, liveDuration);

    switch (variant) {
      case TimerDisplayVariant.glassMatrix:
        return _buildGlassMatrixLayout(context, breakdown);
      case TimerDisplayVariant.radialMinimal:
        return _buildRadialMinimalLayout(context, breakdown);
    }
  }

  /// Proposal 1: Glass Matrix Layout
  Widget _buildGlassMatrixLayout(BuildContext context, TimeBreakdown breakdown) {
    final List<TimeSegment> heroSegments = breakdown.getHeroSegments();
    final List<TimeSegment> subSegments = breakdown.getSubSegments();

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        // 1. Hero Metric (Primary Record / PR) - Large, Bold, Solid Pure White
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: heroSegments.map((TimeSegment segment) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: "${segment.value}",
                        style: GoogleFonts.rajdhani(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                          shadows: <Shadow>[
                            Shadow(
                              color: primaryColor.withOpacity(0.7),
                              blurRadius: 16,
                            ),
                            Shadow(
                              color: Colors.black.withOpacity(0.8),
                              offset: const Offset(1, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const WidgetSpan(child: SizedBox(width: 3)),
                      TextSpan(
                        text: segment.unit,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withOpacity(0.85),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 10),

        // 2. Sub-Metrics Derli Toplu Glass Wrap Matrix
        if (subSegments.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
                width: 0.8,
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: subSegments.map((TimeSegment segment) {
                return Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: "${segment.value}",
                        style: GoogleFonts.rajdhani(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const WidgetSpan(child: SizedBox(width: 2)),
                      TextSpan(
                        text: segment.unit,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w300,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  /// Proposal 2: Radial Minimalist Matrix Layout
  Widget _buildRadialMinimalLayout(BuildContext context, TimeBreakdown breakdown) {
    final List<TimeSegment> heroSegments = breakdown.getHeroSegments();
    final List<TimeSegment> subSegments = breakdown.getSubSegments();

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        // 1. Stacked Hero Numbers & Cyan Label
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: heroSegments.map((TimeSegment segment) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      "${segment.value}",
                      style: GoogleFonts.rajdhani(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                        shadows: <Shadow>[
                          Shadow(
                            color: primaryColor.withOpacity(0.8),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      segment.unit.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 12),

        // 2. Symmetric Sub-Metrics Matrix Row
        if (subSegments.isNotEmpty)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (int i = 0; i < subSegments.length; i++) ...<Widget>[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6.0),
                      child: Text(
                        "•",
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: "${subSegments[i].value}",
                          style: GoogleFonts.rajdhani(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        const WidgetSpan(child: SizedBox(width: 2)),
                        TextSpan(
                          text: subSegments[i].unit,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w300,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class TimeSegment {
  final int value;
  final String unit;

  const TimeSegment(this.value, this.unit);
}

class TimeBreakdown {
  final int years;
  final int months;
  final int weeks;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;

  const TimeBreakdown({
    required this.years,
    required this.months,
    required this.weeks,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  static TimeBreakdown calculate(DateTime startDate, Duration liveDuration) {
    final DateTime now = startDate.add(liveDuration);
    if (now.isBefore(startDate)) {
      return const TimeBreakdown(
        years: 0,
        months: 0,
        weeks: 0,
        days: 0,
        hours: 0,
        minutes: 0,
        seconds: 0,
      );
    }

    int years = now.year - startDate.year;
    int months = now.month - startDate.month;
    int days = now.day - startDate.day;

    if (days < 0) {
      months--;
      final int daysInLastMonth = DateTime(now.year, now.month, 0).day;
      days += daysInLastMonth;
    }

    if (months < 0) {
      years--;
      months += 12;
    }

    final int weeks = days ~/ 7;
    final int remainingDays = days % 7;

    final int hours = liveDuration.inHours % 24;
    final int minutes = liveDuration.inMinutes % 60;
    final int seconds = liveDuration.inSeconds % 60;

    return TimeBreakdown(
      years: years,
      months: months,
      weeks: weeks,
      days: remainingDays,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );
  }

  List<TimeSegment> getHeroSegments() {
    if (years > 0 || months > 0) {
      final List<TimeSegment> list = <TimeSegment>[];
      if (years > 0) list.add(TimeSegment(years, "Yıl"));
      if (months > 0) list.add(TimeSegment(months, "Ay"));
      return list;
    } else if (weeks > 0 || days > 0) {
      final List<TimeSegment> list = <TimeSegment>[];
      if (weeks > 0) list.add(TimeSegment(weeks, "Hafta"));
      if (days > 0) list.add(TimeSegment(days, "Gün"));
      return list;
    } else if (hours > 0) {
      return <TimeSegment>[TimeSegment(hours, "Saat"), TimeSegment(minutes, "Dk")];
    } else {
      return <TimeSegment>[TimeSegment(minutes, "Dk"), TimeSegment(seconds, "Sn")];
    }
  }

  List<TimeSegment> getSubSegments() {
    final List<TimeSegment> list = <TimeSegment>[];
    if (years > 0 || months > 0) {
      if (weeks > 0) list.add(TimeSegment(weeks, "Hafta"));
      if (days > 0) list.add(TimeSegment(days, "Gün"));
      list.add(TimeSegment(hours, "Saat"));
      list.add(TimeSegment(minutes, "Dk"));
      list.add(TimeSegment(seconds, "Sn"));
    } else if (weeks > 0 || days > 0) {
      list.add(TimeSegment(hours, "Saat"));
      list.add(TimeSegment(minutes, "Dk"));
      list.add(TimeSegment(seconds, "Sn"));
    } else if (hours > 0) {
      list.add(TimeSegment(seconds, "Sn"));
    }
    return list;
  }
}
