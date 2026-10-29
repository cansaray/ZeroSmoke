import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../models/health_milestone.dart';
import '../providers/stats_provider.dart';
import '../screens/health_gains_screen.dart';
import 'particle_painter.dart';

class HealthMilestoneCard extends ConsumerStatefulWidget {
  final HealthMilestone milestone;
  final double progress;
  final VoidCallback onTap;
  final bool initiallyExpanded;
  final bool isFocus;
  final bool isDashboardView;

  const HealthMilestoneCard({
    super.key,
    required this.milestone,
    required this.progress,
    required this.onTap,
    this.initiallyExpanded = false,
    this.isFocus = false,
    this.isDashboardView = false,
  });

  @override
  ConsumerState<HealthMilestoneCard> createState() => _HealthMilestoneCardState();
}

class _HealthMilestoneCardState extends ConsumerState<HealthMilestoneCard> with TickerProviderStateMixin {
  late AnimationController _particleController;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _particleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = widget.progress >= 1.0;
    final bool isInProgress = widget.progress > 0.0 && widget.progress < 1.0;
    final bool isLocked = widget.progress == 0.0;

    final Color statusColor = isCompleted
        ? Colors.greenAccent
        : (isInProgress ? Colors.cyanAccent : Colors.white38);

    // Standardized typography style for milestone titles
    final TextStyle standardizedTitleStyle = GoogleFonts.plusJakartaSans(
      fontWeight: FontWeight.w800,
      fontSize: 14,
      height: 1.25,
      letterSpacing: 0.1,
      color: Colors.white,
    );

    // Dashboard View (Compact)
    if (widget.isDashboardView) {
      return Semantics(
        label: "${widget.milestone.title} iyileşmesi, süre: ${widget.milestone.timeText}, ilerleme: %${(widget.progress * 100).toInt()}",
        button: true,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            HealthGainsScreen.navigateTo(context);
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: <Widget>[
                _buildIconStack(isCompleted, isInProgress, isLocked, statusColor),
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: standardizedTitleStyle,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.milestone.timeText,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: statusColor.withOpacity(0.35),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        "%${(widget.progress * 100).toInt()}",
                        style: GoogleFonts.jetBrainsMono(
                          color: statusColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Glassmorphic Styling for Health Screen List View
    final Border cardBorder = isCompleted
        ? Border.all(color: Colors.greenAccent.withOpacity(0.45), width: 1.2)
        : (isInProgress
            ? Border.all(color: Colors.cyanAccent, width: 1.4)
            : Border.all(color: Colors.white.withOpacity(0.10), width: 0.8));

    final List<BoxShadow> cardShadows = isInProgress
        ? <BoxShadow>[
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.25),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ]
        : <BoxShadow>[];

    Widget cardChild = RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF14171F).withOpacity(0.92),
          borderRadius: BorderRadius.circular(24),
          border: cardBorder,
          boxShadow: cardShadows,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _buildIconStack(isCompleted, isInProgress, isLocked, statusColor),
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: standardizedTitleStyle,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _buildTrailingBadge(isCompleted, isInProgress, isLocked, statusColor),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.milestone.getLocalizedDescription(ref.watch(localeProvider).languageCode),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white70,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  isCompleted ? Icons.check_circle_outline_rounded : Icons.timer_outlined,
                  size: 14,
                  color: statusColor,
                ),
                const SizedBox(width: 6),
                Text(
                  widget.milestone.getLocalizedTimeText(ref.watch(localeProvider).languageCode),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
                if (isCompleted) ...[
                  const Spacer(),
                  InkWell(
                    onTap: () => _showShareDialog(),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.greenAccent.withOpacity(0.35),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.share_rounded,
                            size: 13,
                            color: Colors.greenAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "PAYLAŞ",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: Colors.greenAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );

    if (isLocked) {
      cardChild = Opacity(opacity: 0.60, child: cardChild);
    }

    return Semantics(
      label: "${widget.milestone.title} iyileşmesi, süre: ${widget.milestone.timeText}, ilerleme: %${(widget.progress * 100).toInt()}",
      button: true,
      child: RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: cardChild,
        ),
      ),
    );
  }

  Widget _buildIconStack(
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
  ) {
    final Color activeRingColor = isCompleted ? Colors.greenAccent : Colors.cyanAccent;
    final Color iconColor = isCompleted ? Colors.greenAccent : Colors.white;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: <Widget>[
        if (isInProgress)
          RepaintBoundary(
            child: CustomPaint(
              painter: RadialParticlePainter(
                animation: _particleController,
                color: activeRingColor,
              ),
              child: const SizedBox(width: 52, height: 52),
            ),
          ),
        CustomPaint(
          painter: _IconProgressGlowRingPainter(
            progress: widget.progress,
            activeColor: activeRingColor,
            trackColor: Colors.white.withOpacity(0.12),
          ),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isCompleted
                  ? Colors.greenAccent.withOpacity(0.18)
                  : Colors.black.withOpacity(0.40),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: isCompleted
                ? _ShimmerIcon(
                    icon: widget.milestone.icon,
                    color: iconColor,
                    size: 22,
                  )
                : Icon(
                    widget.milestone.icon,
                    color: iconColor,
                    size: 22,
                  ),
          ),
        ),

        if (isCompleted)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(1),
              child: const Icon(
                Icons.star_rounded,
                color: Colors.amberAccent,
                size: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTrailingBadge(
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
  ) {
    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.greenAccent.withOpacity(0.15),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.greenAccent.withOpacity(0.35),
            width: 0.8,
          ),
        ),
        child: const Icon(
          Icons.check_circle_rounded,
          color: Colors.greenAccent,
          size: 18,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: statusColor.withOpacity(0.35),
          width: 0.8,
        ),
      ),
      child: Text(
        "%${(widget.progress * 100).toInt()}",
        style: GoogleFonts.jetBrainsMono(
          color: statusColor,
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }

  void _showShareDialog() {
    final stats = ref.watch(quitStatsProvider).value;
    final String milestoneTitle = widget.milestone.title;
    final String milestoneSubtitle = widget.milestone.timeText;
    final GlobalKey globalKey = GlobalKey();

    String badgeName = "Kardiyo Gücü";
    if (milestoneTitle.toLowerCase().contains("hücre") || milestoneTitle.toLowerCase().contains("oksijen")) {
      badgeName = "Hücresel Yenilenme";
    } else if (milestoneTitle.toLowerCase().contains("bronş") || milestoneTitle.toLowerCase().contains("nefes") || milestoneTitle.toLowerCase().contains("solunum")) {
      badgeName = "Bronş Rahatlaması";
    } else if (milestoneTitle.toLowerCase().contains("enerji") || milestoneTitle.toLowerCase().contains("kalp")) {
      badgeName = "Zirve Performans";
    } else {
      badgeName = "Sağlık Zaferi";
    }

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (BuildContext context) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.85,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F1115).withOpacity(0.92),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.40),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.greenAccent.withOpacity(0.20),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "BAŞARI KARTI",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      RepaintBoundary(
                        key: globalKey,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.12),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.greenAccent.withOpacity(0.15),
                                  border: Border.all(
                                    color: Colors.greenAccent,
                                    width: 2.0,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.greenAccent.withOpacity(0.4),
                                      blurRadius: 15,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    widget.milestone.icon,
                                    color: Colors.greenAccent,
                                    size: 32,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.amberAccent.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.amberAccent.withOpacity(0.5)),
                                ),
                                child: Text(
                                  badgeName,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.amberAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                milestoneTitle,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                milestoneSubtitle,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.greenAccent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (stats != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  "+${stats.lifeRegainedMinutes.toStringAsFixed(0)} dk Yaşam Kazancı",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.shield_rounded, color: Colors.cyanAccent, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'app_name'),
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            HapticFeedback.heavyImpact();
                            try {
                              final RenderRepaintBoundary boundary = globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
                              final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
                              final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
                              final Uint8List pngBytes = byteData!.buffer.asUint8List();

                              final Directory tempDir = await getTemporaryDirectory();
                              final File file = File('${tempDir.path}/nefesplus_success_${DateTime.now().millisecondsSinceEpoch}.png');
                              await file.writeAsBytes(pngBytes);

                              if (!context.mounted) return;
                              Navigator.pop(context);

                              await Share.shareXFiles(
                                [XFile(file.path)],
                                text: "Nefes+ ile '$milestoneTitle' ($milestoneSubtitle) biyolojik iyileşme başarısını kazandım! 🚀",
                              );
                            } catch (e) {
                              debugPrint("Error sharing image: $e");
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("${DynamicTranslations.get(ref.read(localeProvider).languageCode, 'share_error')}: $e"),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.greenAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 4,
                            shadowColor: Colors.greenAccent.withOpacity(0.5),
                          ),
                          child: Text(
                            "Şimdi Paylaş",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white54,
                        ),
                        child: Text(
                          "Kapat",
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _IconProgressGlowRingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _IconProgressGlowRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width / 2) + 3;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final Paint progressPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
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
  bool shouldRepaint(covariant _IconProgressGlowRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _ShimmerIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _ShimmerIcon({
    required this.icon,
    required this.color,
    required this.size,
  });

  @override
  State<_ShimmerIcon> createState() => _ShimmerIconState();
}

class _ShimmerIconState extends State<_ShimmerIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double v = _controller.value * 2 - 0.5;
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.color,
                Colors.white,
                widget.color,
              ],
              stops: [
                (v - 0.3).clamp(0.0, 1.0),
                v.clamp(0.0, 1.0),
                (v + 0.3).clamp(0.0, 1.0),
              ],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcIn,
          child: Icon(widget.icon, color: widget.color, size: widget.size),
        );
      },
    );
  }
}
