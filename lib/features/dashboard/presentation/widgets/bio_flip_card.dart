import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zero_smoke/core/services/sensory_manager.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';

import '../../models/health_milestone.dart';
import '../providers/stats_provider.dart';

/// Interactive 3D Flip Card Widget for Biological Recovery Phases
/// Features a horizontal Y-axis 3D flip animation with Glassmorphism styling.
class BioFlipCard extends ConsumerStatefulWidget {
  final HealthMilestone milestone;
  final double progress; // 0.0 to 1.0
  final VoidCallback? onShare;
  final VoidCallback? onTap;
  final bool isDashboardView;
  final double? height;

  const BioFlipCard({
    super.key,
    required this.milestone,
    required this.progress,
    this.onShare,
    this.onTap,
    this.isDashboardView = false,
    this.height,
  });

  @override
  ConsumerState<BioFlipCard> createState() => _BioFlipCardState();
}

class _BioFlipCardState extends ConsumerState<BioFlipCard> {
  bool _isFlipped = false;

  void _toggleFlip() {
    SensoryManager.instance.playCardFlipOrUnlock();
    HapticFeedback.lightImpact();
    setState(() {
      _isFlipped = !_isFlipped;
    });
    if (widget.onTap != null) {
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double clampedProgress = widget.progress.clamp(0.0, 1.0);
    final bool isCompleted = clampedProgress >= 1.0;
    final bool isInProgress = clampedProgress > 0.0 && clampedProgress < 1.0;
    final int percentInt = (clampedProgress * 100).toInt();

    // Neon Border and Glow Styling
    final Color neonColor = isCompleted
        ? const Color(0xFF00FF87) // Neon Green for completed
        : (isInProgress
            ? const Color(0xFF00E5FF) // Cyan for active
            : Colors.white.withValues(alpha: 0.18));

    final List<BoxShadow> glowShadows = (isCompleted || isInProgress)
        ? <BoxShadow>[
            BoxShadow(
              color: neonColor.withValues(alpha: 0.25),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ]
        : <BoxShadow>[];

    final double cardHeight = widget.height ?? (widget.isDashboardView ? 200.0 : 220.0);

    return Semantics(
      label: "${widget.milestone.title}, ${widget.milestone.timeText}, ilerleme: %$percentInt.",
      hint: "Detayları ve biyolojik etkiyi görmek için dokunun",
      button: true,
      onTap: _toggleFlip,
      child: GestureDetector(
        onTap: _toggleFlip,
        behavior: HitTestBehavior.opaque,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: _isFlipped ? math.pi : 0.0),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          builder: (BuildContext context, double angle, Widget? child) {
            final bool isFront = angle < (math.pi / 2);

            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // Realistic 3D perspective depth
                ..rotateY(angle),
              alignment: Alignment.center,
              child: isFront
                  ? _buildGlassCardWrapper(
                      cardHeight: cardHeight,
                      neonColor: neonColor,
                      glowShadows: glowShadows,
                      child: _buildFrontSide(
                        neonColor: neonColor,
                        progress: clampedProgress,
                        isCompleted: isCompleted,
                        isInProgress: isInProgress,
                      ),
                    )
                  : Transform(
                      // Mirror rotation inversion so back side text renders correctly
                      transform: Matrix4.identity()..rotateY(math.pi),
                      alignment: Alignment.center,
                      child: _buildGlassCardWrapper(
                        cardHeight: cardHeight,
                        neonColor: neonColor,
                        glowShadows: glowShadows,
                        child: _buildBackSide(
                          neonColor: neonColor,
                          isCompleted: isCompleted,
                        ),
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  /// Glassmorphism Base Container with Fixed Height
  Widget _buildGlassCardWrapper({
    required double cardHeight,
    required Color neonColor,
    required List<BoxShadow> glowShadows,
    required Widget child,
  }) {
    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: glowShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: cardHeight,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF121620).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: neonColor.withOpacity(0.45),
              width: 1.2,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1A1F2C).withOpacity(0.92),
                const Color(0xFF0D1017).withOpacity(0.85),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  /// Front Side (Minimalist Dashboard View)
  Widget _buildFrontSide({
    required Color neonColor,
    required double progress,
    required bool isCompleted,
    required bool isInProgress,
  }) {
    final int percentInt = (progress * 100).toInt();

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Header Row: Status badge & Flip Hint
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: neonColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: neonColor.withOpacity(0.35),
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isCompleted
                        ? Icons.check_circle_rounded
                        : (isInProgress ? Icons.bolt_rounded : Icons.lock_outline_rounded),
                    size: 13,
                    color: neonColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.milestone.timeText.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      color: neonColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withOpacity(0.12),
                  width: 0.6,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.threed_rotation_rounded,
                    size: 14,
                    color: Colors.white.withOpacity(0.65),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "ÇEVİR",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.65),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Prominent Icon inside Progress Ring
        CustomPaint(
          painter: _BioProgressRingPainter(
            progress: progress,
            activeColor: neonColor,
            trackColor: Colors.white.withOpacity(0.1),
          ),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: neonColor.withOpacity(0.12),
            ),
            alignment: Alignment.center,
            child: Icon(
              widget.milestone.icon,
              color: neonColor,
              size: 30,
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Phase Title
        Text(
          widget.milestone.title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontSize: widget.isDashboardView ? 15 : 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),

        const SizedBox(height: 6),

        // Clear Progress Indicator & Percentage
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: neonColor.withOpacity(0.20),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: neonColor.withOpacity(0.4),
                  width: 0.8,
                ),
              ),
              child: Text(
                "%$percentInt",
                style: GoogleFonts.jetBrainsMono(
                  color: neonColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isCompleted
                  ? "Tamamlandı"
                  : (isInProgress ? "Devam Ediyor" : "Henüz Başlamadı"),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Back Side (Detailed Lore & Action View)
  Widget _buildBackSide({
    required Color neonColor,
    required bool isCompleted,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.biotech_rounded,
                  size: 16,
                  color: neonColor,
                ),
                const SizedBox(width: 6),
                Text(
                  "BİYOLOJİK ETKİ",
                  style: GoogleFonts.plusJakartaSans(
                    color: neonColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withOpacity(0.12),
                  width: 0.6,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.undo_rounded,
                    size: 14,
                    color: Colors.white.withOpacity(0.65),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "GERİ",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.65),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Detailed Biological Description Text
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                widget.milestone.description,
                textAlign: TextAlign.left,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white.withOpacity(0.88),
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Time Requirement & Share Action Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: Colors.white60,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.milestone.timeText,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

            // "PAYLAŞ" (Share) Action Button
            InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                if (widget.onShare != null) {
                  widget.onShare!();
                } else {
                  _triggerShare(context);
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: neonColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: neonColor.withOpacity(0.50),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: neonColor.withOpacity(0.20),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.share_rounded,
                      size: 14,
                      color: neonColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "PAYLAŞ",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: neonColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Default Share Action Trigger
  void _triggerShare(BuildContext context) {
    final stats = ref.read(quitStatsProvider).value;
    final String title = widget.milestone.title;
    final String time = widget.milestone.timeText;

    String shareText = "Nefes+ ile '$title' ($time) biyolojik iyileşme evresini tamamladım! 🚀";
    if (stats != null) {
      shareText += "\n\n${CurrencyFormatter.formatInteger(stats.notSmokedCount)} sigaradan uzak durdum ve +${CurrencyFormatter.formatInteger(stats.lifeRegainedMinutes.toInt())} dakika yaşam kazandım.";
    }

    Share.share(shareText);
  }
}

/// Circular Progress Ring Painter for the Front Side Icon
class _BioProgressRingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _BioProgressRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width / 2) + 4;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    final Paint progressPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BioProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
