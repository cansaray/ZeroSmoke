import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Elite 3-Tier Pyramid Smoke-Free Timer Widget.
///
/// Features a strict 3-tier typographic hierarchy:
/// - Layer 1 (Hero PR): ExtraBold numbers, Light units, 100% pure white.
/// - Layer 2 (Destek): SemiBold numbers, Light units, 80% white opacity, with subtle vertical divider.
/// - Layer 3 (Mikro): Regular numbers, Light units, 60% white opacity, with subtle vertical divider.
///
/// Tabular figures enabled on ALL text styles to guarantee zero horizontal jitter.
/// Seconds are completely removed from text block (deferred to dynamic comet circle).
class SmokeFreeTimerWidget extends StatelessWidget {
  final DateTime startDate;
  final Duration liveDuration;
  final Color primaryColor;

  const SmokeFreeTimerWidget({
    super.key,
    required this.startDate,
    required this.liveDuration,
    this.primaryColor = const Color(0xFF00D4FF),
  });

  @override
  Widget build(BuildContext context) {
    final TimeBreakdown breakdown = TimeBreakdown.calculate(startDate, liveDuration);

    final List<TimeSegment>? layer1 = breakdown.getPyramidLayer1();
    final List<TimeSegment>? layer2 = breakdown.getPyramidLayer2();
    final List<TimeSegment>? layer3 = breakdown.getPyramidLayer3();

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // 1. Katman: Hero PR (Devasa Punto, %100 Beyaz, ExtraBold Rakamlar + Light Birimler)
          if (layer1 != null && layer1.isNotEmpty)
            _buildHeroLayer(layer1),

          // 2. Katman: Destek (Orta Punto, %80 Opaklık, SemiBold Rakamlar + Ayırıcı)
          if (layer2 != null && layer2.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            _buildSupportingLayer(layer2),
          ],

          // 3. Katman: Mikro (Küçük Punto, %60 Opaklık, Regular Rakamlar + Ayırıcı)
          if (layer3 != null && layer3.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            _buildMicroLayer(layer3),
          ],
        ],
      ),
    );
  }

  /// 1. Katman (Hero PR)
  Widget _buildHeroLayer(List<TimeSegment> segments) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < segments.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 8),
            Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: "${segments[i].value}",
                    style: GoogleFonts.rajdhani(
                      fontSize: 30,
                      fontWeight: FontWeight.w800, // ExtraBold
                      color: Colors.white,
                      letterSpacing: -0.5,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                      shadows: <Shadow>[
                        Shadow(
                          color: primaryColor.withOpacity(0.65),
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
                    text: segments[i].unit,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w300, // Light
                      color: Colors.white,
                      letterSpacing: 0.4,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 2. Katman (Destek)
  Widget _buildSupportingLayer(List<TimeSegment> segments) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < segments.length; i++) ...<Widget>[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  "|",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withOpacity(0.30),
                  ),
                ),
              ),
            Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: "${segments[i].value}",
                    style: GoogleFonts.rajdhani(
                      fontSize: 16,
                      fontWeight: FontWeight.w600, // SemiBold
                      color: Colors.white.withOpacity(0.80),
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const WidgetSpan(child: SizedBox(width: 3)),
                  TextSpan(
                    text: segments[i].unit,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w300, // Light
                      color: Colors.white.withOpacity(0.80),
                      letterSpacing: 0.3,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 3. Katman (Mikro)
  Widget _buildMicroLayer(List<TimeSegment> segments) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < segments.length; i++) ...<Widget>[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: Text(
                  "|",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withOpacity(0.24),
                  ),
                ),
              ),
            Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: "${segments[i].value}",
                    style: GoogleFonts.rajdhani(
                      fontSize: 13,
                      fontWeight: FontWeight.w400, // Regular
                      color: Colors.white.withOpacity(0.60),
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const WidgetSpan(child: SizedBox(width: 3)),
                  TextSpan(
                    text: segments[i].unit,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w300, // Light
                      color: Colors.white.withOpacity(0.60),
                      letterSpacing: 0.2,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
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

  const TimeBreakdown({
    required this.years,
    required this.months,
    required this.weeks,
    required this.days,
    required this.hours,
    required this.minutes,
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

    return TimeBreakdown(
      years: years,
      months: months,
      weeks: weeks,
      days: remainingDays,
      hours: hours,
      minutes: minutes,
    );
  }

  /// 1. Katman (Hero PR)
  List<TimeSegment>? getPyramidLayer1() {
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
    } else if (hours > 0 || minutes > 0) {
      final List<TimeSegment> list = <TimeSegment>[];
      if (hours > 0) list.add(TimeSegment(hours, "Saat"));
      list.add(TimeSegment(minutes, "Dk"));
      return list;
    } else {
      return <TimeSegment>[const TimeSegment(0, "Dk")];
    }
  }

  /// 2. Katman (Destek)
  List<TimeSegment>? getPyramidLayer2() {
    if (years > 0 || months > 0) {
      final List<TimeSegment> list = <TimeSegment>[];
      if (weeks > 0) list.add(TimeSegment(weeks, "Hafta"));
      if (days > 0) list.add(TimeSegment(days, "Gün"));
      if (list.isEmpty && (hours > 0 || minutes > 0)) {
        list.add(TimeSegment(hours, "Saat"));
        list.add(TimeSegment(minutes, "Dk"));
      }
      return list.isNotEmpty ? list : null;
    } else if (weeks > 0 || days > 0) {
      final List<TimeSegment> list = <TimeSegment>[];
      if (hours > 0) list.add(TimeSegment(hours, "Saat"));
      list.add(TimeSegment(minutes, "Dk"));
      return list;
    } else {
      return null;
    }
  }

  /// 3. Katman (Mikro)
  List<TimeSegment>? getPyramidLayer3() {
    if ((years > 0 || months > 0) && (weeks > 0 || days > 0)) {
      return <TimeSegment>[TimeSegment(hours, "Saat"), TimeSegment(minutes, "Dk")];
    } else {
      return null;
    }
  }
}
