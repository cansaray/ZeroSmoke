import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class FullPrecisionTickerDialog extends ConsumerStatefulWidget {
  final DateTime startDate;

  const FullPrecisionTickerDialog({super.key, required this.startDate});

  static void show(BuildContext context, DateTime startDate) {
    HapticFeedback.lightImpact();
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Kapat',
      barrierColor: Colors.black.withOpacity(0.70),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return FullPrecisionTickerDialog(startDate: startDate);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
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

    // Dynamic max days in current month (handles February leap years 28/29, 30, and 31 days)
    final int maxDaysInCurrentMonth =
        DateTime(now.year, now.month + 1, 0).day;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.92,
            constraints: const BoxConstraints(maxWidth: 420),
            margin: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00E676).withOpacity(0.12),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.6),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header Section (Overflow Safe with Expanded)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00E676).withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.access_time_filled_rounded,
                                    color: Color(0xFF00E676),
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "ZAMAN ANALİZİ",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Canlı Sigarasızlık Süresi",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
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
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.of(context).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Row 1: Years (0-15), Months (0-12), Weeks (0-4)
                      Row(
                        children: [
                          Expanded(
                            child: _GaugeRingCard(
                              title: "YIL",
                              value: years,
                              maxValue: 15,
                              unitSuffix: "Yıl",
                              accentColor: const Color(0xFFA855F7),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _GaugeRingCard(
                              title: "AY",
                              value: months,
                              maxValue: 12,
                              unitSuffix: "Ay",
                              accentColor: const Color(0xFF06B6D4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _GaugeRingCard(
                              title: "HAFTA",
                              value: weeks,
                              maxValue: 4,
                              unitSuffix: "Hft",
                              accentColor: const Color(0xFFF59E0B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Row 2: Days (1-maxDaysInCurrentMonth), Hours (0-24)
                      Row(
                        children: [
                          Expanded(
                            child: _GaugeRingCard(
                              title: "GÜN",
                              value: days,
                              maxValue: maxDaysInCurrentMonth,
                              unitSuffix: "Gün",
                              accentColor: const Color(0xFF10B981),
                              ringSize: 84,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _GaugeRingCard(
                              title: "SAAT",
                              value: hours,
                              maxValue: 24,
                              unitSuffix: "Saat",
                              accentColor: const Color(0xFF3B82F6),
                              ringSize: 84,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Row 3: Minutes (0-60), Seconds (0-60, live)
                      Row(
                        children: [
                          Expanded(
                            child: _GaugeRingCard(
                              title: "DAKİKA",
                              value: minutes,
                              maxValue: 60,
                              unitSuffix: "Dk",
                              accentColor: const Color(0xFF38BDF8),
                              ringSize: 84,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _GaugeRingCard(
                              title: "SANİYE",
                              value: seconds,
                              maxValue: 60,
                              unitSuffix: "Sn",
                              accentColor: const Color(0xFF00E676),
                              isLive: true,
                              ringSize: 84,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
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
    this.ringSize = 64.0,
  });

  @override
  Widget build(BuildContext context) {
    final double progress =
        maxValue > 0 ? (value / maxValue.toDouble()).clamp(0.0, 1.0) : 0.0;
    final String formattedValue = value.toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLive
              ? accentColor.withOpacity(0.6)
              : Colors.white.withOpacity(0.08),
          width: isLive ? 1.5 : 1.0,
        ),
        boxShadow: isLive
            ? [
                BoxShadow(
                  color: accentColor.withOpacity(0.25),
                  blurRadius: 16,
                  spreadRadius: 2,
                )
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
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
                    trackColor: Colors.white.withOpacity(0.10),
                    strokeWidth: isLive ? 6.5 : 5.5,
                  ),
                ),
                Text(
                  formattedValue,
                  style: GoogleFonts.rajdhani(
                    fontSize: isLive ? 22 : 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    shadows: isLive
                        ? [
                            Shadow(
                              color: accentColor.withOpacity(0.8),
                              blurRadius: 8,
                            )
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Title
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: isLive ? accentColor : Colors.white70,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 3),
          // Value / Max Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "$value / $maxValue $unitSuffix",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9.0,
                fontWeight: FontWeight.w700,
                color: isLive ? accentColor : accentColor.withOpacity(0.9),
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
    final endAngle = startAngle + sweepAngle;

    // 1. Inner Circle Background & Glow
    final double innerRadius = radius * 0.45;
    
    // Inner dark background
    final innerBgPaint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, innerBgPaint);

    // Inner glowing border
    final innerBorderGlowPaint = Paint()
      ..color = accentColor.withOpacity(0.5)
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
    const double gapAngle = math.pi / 180 * 2.5; // 2.5 degrees gap
    final double segmentAngle = (2 * math.pi / totalSegments) - gapAngle;

    final Paint midTrackPaint = Paint()
      ..color = trackColor.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    final Paint midProgressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    for (int i = 0; i < totalSegments; i++) {
      final double currentStartAngle = startAngle + (i * (segmentAngle + gapAngle));
      // Check if this segment falls under progress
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

    // Draw concentric lines to create a grid effect over the segments
    final Paint gridLinePaint = Paint()
      ..color = const Color(0xFF1E293B).withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    
    canvas.drawCircle(center, midRadiusBase - midStrokeWidth / 4, gridLinePaint);
    canvas.drawCircle(center, midRadiusBase + midStrokeWidth / 4, gridLinePaint);

    // 3. Outer Dashed Ring
    final double outerDashRadius = radius * 0.92;
    final double outerDashLength = radius * 0.06;
    const int totalOuterDashes = 72;
    
    final Paint outerDashTrackPaint = Paint()
      ..color = trackColor.withOpacity(0.2)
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

      // Normalize angle for comparison with sweep angle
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

    // Outer faint continuous line
    final outerRadiusBase = radius * 0.95;
    final Paint outerLinePaint = Paint()
      ..color = trackColor.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawCircle(center, outerRadiusBase, outerLinePaint);

    // 4. Indicator Needle
    if (clampedProgress > 0) {
      final double needleStartX = center.dx + innerRadius * math.cos(endAngle);
      final double needleStartY = center.dy + innerRadius * math.sin(endAngle);
      final double needleEndX = center.dx + outerRadiusBase * math.cos(endAngle);
      final double needleEndY = center.dy + outerRadiusBase * math.sin(endAngle);

      final Paint needlePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      final Paint needleGlowPaint = Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

      canvas.drawLine(Offset(needleStartX, needleStartY), Offset(needleEndX, needleEndY), needleGlowPaint);
      canvas.drawLine(Offset(needleStartX, needleStartY), Offset(needleEndX, needleEndY), needlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugeRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
