import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';

/// Full-Screen "Zaman Analizi" (Time Analysis) Page with High-Precision Gauge Rings & Enriched Readability
class FullPrecisionTickerDialog extends ConsumerStatefulWidget {
  final DateTime startDate;

  const FullPrecisionTickerDialog({super.key, required this.startDate});

  static void show(BuildContext context, DateTime startDate) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) {
          return FullPrecisionTickerDialog(startDate: startDate);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  ConsumerState<FullPrecisionTickerDialog> createState() =>
      _FullPrecisionTickerDialogState();
}

class _FullPrecisionTickerDialogState
    extends ConsumerState<FullPrecisionTickerDialog> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    int years = 0;
    int months = 0;
    int weeks = 0;
    int days = 0;
    int hours = 0;
    int minutes = 0;
    int seconds = 0;

    if (now.isAfter(widget.startDate)) {
      final Duration duration = now.difference(widget.startDate);
      final int totalDays = duration.inDays;
      years = totalDays ~/ 365;
      final int remDaysAfterYears = totalDays % 365;
      months = remDaysAfterYears ~/ 30;
      final int remDaysAfterMonths = remDaysAfterYears % 30;
      weeks = remDaysAfterMonths ~/ 7;
      days = remDaysAfterMonths % 7;

      hours = duration.inHours % 24;
      minutes = duration.inMinutes % 60;
      seconds = duration.inSeconds % 60;
    }

    final int maxDaysInCurrentMonth =
        DateTime(now.year, now.month + 1, 0).day;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: Stack(
        children: [
          // Background Ambient Glows
          Positioned(
            top: -60,
            right: -60,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00E676).withValues(alpha: 0.12),
                ),
              ),
            ),
          ),

          // Main Viewport
          SafeArea(
            child: Column(
              children: [
                // Top App Bar / Navigation Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      // Home / Back Button
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                        tooltip: "Ana Ekran'a Dön",
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).pop();
                        },
                      ),
                      const SizedBox(width: 8),
                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'time_analysis_title'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'time_analysis_subtitle'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(color: Colors.white10, height: 1),

                // Single-Screen Compact Layout
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    child: Column(
                      children: [
                        // Two-Line Textual Time Summary Banner
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B).withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF00E676).withValues(alpha: 0.30),
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E676).withValues(alpha: 0.08),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Line 1: Macro Time Units (Years, Months, Weeks, Days)
                              Builder(
                                builder: (context) {
                                  final String activeLang = ref.watch(localeProvider).languageCode;
                                  String u(String baseKey, int val) => DynamicTranslations.get(activeLang, (val == 0 || val == 1) ? baseKey : '${baseKey}_plural');

                                  return FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _buildTimeSegment(value: years, unit: u('unit_year', years), color: const Color(0xFFA855F7)),
                                        _buildDotSeparator(),
                                        _buildTimeSegment(value: months, unit: u('unit_month', months), color: const Color(0xFF06B6D4)),
                                        _buildDotSeparator(),
                                        _buildTimeSegment(value: weeks, unit: u('unit_week', weeks), color: const Color(0xFFF59E0B)),
                                        _buildDotSeparator(),
                                        _buildTimeSegment(value: days, unit: u('unit_day', days), color: const Color(0xFF10B981)),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 4),
                              const Divider(color: Colors.white10, height: 1, indent: 16, endIndent: 16),
                              const SizedBox(height: 4),
                              // Line 2: Live Micro Time Units (Hours, Minutes, Seconds)
                              Builder(
                                builder: (context) {
                                  final String activeLang = ref.watch(localeProvider).languageCode;
                                  String u(String baseKey, int val) => DynamicTranslations.get(activeLang, (val == 0 || val == 1) ? baseKey : '${baseKey}_plural');

                                  return FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _buildTimeSegment(value: hours, unit: u('unit_hour', hours), color: const Color(0xFF3B82F6), padZero: true),
                                        _buildDotSeparator(),
                                        _buildTimeSegment(value: minutes, unit: u('unit_minute', minutes), color: const Color(0xFF38BDF8), padZero: true),
                                        _buildDotSeparator(),
                                        _buildTimeSegment(value: seconds, unit: u('unit_second', seconds), color: const Color(0xFF00E676), padZero: true, isLive: true),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        // Row 1: Years, Months, Weeks
                        Builder(
                          builder: (context) {
                            final String activeLang = ref.watch(localeProvider).languageCode;
                            String u(String baseKey, int val) => DynamicTranslations.get(activeLang, (val == 0 || val == 1) ? baseKey : '${baseKey}_plural');

                            return Row(
                              children: [
                                Expanded(
                                  child: _GaugeRingCard(
                                    title: u('unit_year', years),
                                    value: years,
                                    maxValue: 15,
                                    unitSuffix: u('unit_year', years),
                                    accentColor: const Color(0xFFA855F7),
                                    ringSize: 68,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _GaugeRingCard(
                                    title: u('unit_month', months),
                                    value: months,
                                    maxValue: 12,
                                    unitSuffix: u('unit_month', months),
                                    accentColor: const Color(0xFF06B6D4),
                                    ringSize: 68,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _GaugeRingCard(
                                    title: u('unit_week', weeks),
                                    value: weeks,
                                    maxValue: 4,
                                    unitSuffix: u('unit_week', weeks),
                                    accentColor: const Color(0xFFF59E0B),
                                    ringSize: 68,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 10),

                        // Row 2: Days, Hours
                        Builder(
                          builder: (context) {
                            final String activeLang = ref.watch(localeProvider).languageCode;
                            String u(String baseKey, int val) => DynamicTranslations.get(activeLang, (val == 0 || val == 1) ? baseKey : '${baseKey}_plural');

                            return Row(
                              children: [
                                Expanded(
                                  child: _GaugeRingCard(
                                    title: u('unit_day', days),
                                    value: days,
                                    maxValue: maxDaysInCurrentMonth,
                                    unitSuffix: u('unit_day', days),
                                    accentColor: const Color(0xFF10B981),
                                    ringSize: 90,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _GaugeRingCard(
                                    title: u('unit_hour', hours),
                                    value: hours,
                                    maxValue: 24,
                                    unitSuffix: u('unit_hour', hours),
                                    accentColor: const Color(0xFF3B82F6),
                                    ringSize: 90,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 10),

                        // Row 3: Minutes, Seconds
                        Builder(
                          builder: (context) {
                            final String activeLang = ref.watch(localeProvider).languageCode;
                            String u(String baseKey, int val) => DynamicTranslations.get(activeLang, (val == 0 || val == 1) ? baseKey : '${baseKey}_plural');

                            return Row(
                              children: [
                                Expanded(
                                  child: _GaugeRingCard(
                                    title: u('unit_minute', minutes),
                                    value: minutes,
                                    maxValue: 60,
                                    unitSuffix: u('unit_minute', minutes),
                                    accentColor: const Color(0xFF38BDF8),
                                    ringSize: 90,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _GaugeRingCard(
                                    title: u('unit_second', seconds),
                                    value: seconds,
                                    maxValue: 60,
                                    unitSuffix: u('unit_second', seconds),
                                    accentColor: const Color(0xFF00E676),
                                    isLive: true,
                                    ringSize: 90,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSegment({
    required int value,
    required String unit,
    required Color color,
    bool padZero = false,
    bool isLive = false,
  }) {
    final String formattedVal =
        padZero ? value.toString().padLeft(2, '0') : '$value';

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          formattedVal,
          style: GoogleFonts.rajdhani(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontFeatures: const [FontFeature.tabularFigures()],
            shadows: isLive
                ? [
                    Shadow(
                      color: color.withValues(alpha: 0.80),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          unit,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: color,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _buildDotSeparator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Text(
        "•",
        style: GoogleFonts.plusJakartaSans(
          color: Colors.white24,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _GaugeRingCard extends StatelessWidget {
  final String title;
  final int value;
  final int maxValue;
  final String unitSuffix;
  final Color accentColor;
  final bool isLive;
  final double ringSize;

  const _GaugeRingCard({
    required this.title,
    required this.value,
    required this.maxValue,
    required this.unitSuffix,
    required this.accentColor,
    this.isLive = false,
    this.ringSize = 56.0,
  });

  @override
  Widget build(BuildContext context) {
    final double progress =
        maxValue > 0 ? (value / maxValue.toDouble()).clamp(0.0, 1.0) : 0.0;
    final String formattedValue = value.toString().padLeft(2, '0');
    final double valueFontSize = (ringSize * 0.32).clamp(20.0, 30.0);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLive
              ? accentColor.withValues(alpha: 0.60)
              : Colors.white.withValues(alpha: 0.08),
          width: isLive ? 1.5 : 1.0,
        ),
        boxShadow: isLive
            ? [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.25),
                  blurRadius: 12,
                  spreadRadius: 1,
                )
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular Ring with Center Text
          SizedBox(
            width: ringSize,
            height: ringSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(ringSize, ringSize),
                  painter: _GaugeRingPainter(
                    progress: progress,
                    accentColor: accentColor,
                    trackColor: Colors.white.withValues(alpha: 0.10),
                    strokeWidth: isLive ? 6.0 : 5.0,
                  ),
                ),
                Text(
                  formattedValue,
                  style: GoogleFonts.rajdhani(
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    shadows: isLive
                        ? [
                            Shadow(
                              color: accentColor.withValues(alpha: 0.80),
                              blurRadius: 8,
                            )
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // Title
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: isLive ? accentColor : Colors.white70,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          // Value / Max Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              "$value / $maxValue $unitSuffix",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9.0,
                fontWeight: FontWeight.w700,
                color: isLive ? accentColor : accentColor.withValues(alpha: 0.90),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugeRingPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final Color trackColor;
  final double strokeWidth;

  _GaugeRingPainter({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
    this.strokeWidth = 6.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    if (radius <= 0) return;

    final clampedProgress = progress.clamp(0.0, 1.0);
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * clampedProgress;

    // 1. Inner Circle Background & Glow
    final double innerRadius = radius * 0.45;

    final innerBgPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.50)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, innerBgPaint);

    final innerBorderGlowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
    canvas.drawCircle(center, innerRadius, innerBorderGlowPaint);

    final innerBorderPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, innerRadius, innerBorderPaint);

    // 2. Middle Segmented Progress Ring
    final double midRadiusBase = radius * 0.68;
    final double midStrokeWidth = radius * 0.22;
    const int totalSegments = 36;
    const double gapAngle = math.pi / 180 * 2.5;
    final double segmentAngle = (2 * math.pi / totalSegments) - gapAngle;

    final Paint midTrackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    final Paint midProgressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    for (int i = 0; i < totalSegments; i++) {
      final double currentStartAngle = startAngle + (i * (segmentAngle + gapAngle));
      if (clampedProgress > 0 && currentStartAngle < startAngle + sweepAngle - (segmentAngle / 2)) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: midRadiusBase),
          currentStartAngle,
          segmentAngle,
          false,
          midProgressPaint,
        );
      } else {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: midRadiusBase),
          currentStartAngle,
          segmentAngle,
          false,
          midTrackPaint,
        );
      }
    }

    final Paint gridLinePaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, midRadiusBase - midStrokeWidth / 4, gridLinePaint);
    canvas.drawCircle(center, midRadiusBase + midStrokeWidth / 4, gridLinePaint);

    // 3. Outer Dashed Ring
    final double outerDashRadius = radius * 0.92;
    final double outerDashLength = radius * 0.06;
    const int totalOuterDashes = 72;

    final Paint outerDashTrackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final Paint outerDashProgressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (int i = 0; i < totalOuterDashes; i++) {
      final double angle = startAngle + (i * (2 * math.pi / totalOuterDashes));
      final double startX = center.dx + (outerDashRadius - outerDashLength) * math.cos(angle);
      final double startY = center.dy + (outerDashRadius - outerDashLength) * math.sin(angle);
      final double endX = center.dx + outerDashRadius * math.cos(angle);
      final double endY = center.dy + outerDashRadius * math.sin(angle);

      double normalizedAngle = angle;
      if (normalizedAngle < startAngle) {
        normalizedAngle += 2 * math.pi;
      }

      if (clampedProgress > 0 && (normalizedAngle - startAngle) <= sweepAngle) {
        canvas.drawLine(Offset(startX, startY), Offset(endX, endY), outerDashProgressPaint);
      } else {
        canvas.drawLine(Offset(startX, startY), Offset(endX, endY), outerDashTrackPaint);
      }
    }

    final outerRadiusBase = radius * 0.95;
    final Paint outerLinePaint = Paint()
      ..color = trackColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawCircle(center, outerRadiusBase, outerLinePaint);

    // 4. Indicator Needle
    if (clampedProgress > 0) {
      final endAngle = startAngle + sweepAngle;
      final needleLength = radius * 0.35;
      final innerNeedlePos = Offset(
        center.dx + (midRadiusBase - needleLength / 2) * math.cos(endAngle),
        center.dy + (midRadiusBase - needleLength / 2) * math.sin(endAngle),
      );
      final outerNeedlePos = Offset(
        center.dx + (midRadiusBase + needleLength / 2) * math.cos(endAngle),
        center.dy + (midRadiusBase + needleLength / 2) * math.sin(endAngle),
      );

      final needleGlowPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
      canvas.drawLine(innerNeedlePos, outerNeedlePos, needleGlowPaint);

      final needlePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawLine(innerNeedlePos, outerNeedlePos, needlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugeRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.trackColor != trackColor;
  }
}
