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
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        widget.milestone.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          height: 1.25,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.milestone.timeText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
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
          ),
        ),
      );
    }

    // Glassmorphic Styling for Health Screen List View
    final Color cardBgColor = Colors.white.withOpacity(0.05);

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

    Widget cardChild = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.hardEdge,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: cardBgColor,
            borderRadius: BorderRadius.circular(24),
            border: cardBorder,
            boxShadow: cardShadows,
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _buildIconStack(isCompleted, isInProgress, isLocked, statusColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildHeaderContent(isCompleted, isInProgress, isLocked, statusColor),
                  ),
                  const SizedBox(width: 8),
                  _buildCompactStatusTag(isCompleted, isInProgress, isLocked, statusColor),
                ],
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(height: 0, width: double.infinity),
                secondChild: ClipRect(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: _buildExpandedContent(isCompleted, isInProgress, isLocked, statusColor),
                  ),
                ),
                crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
                firstCurve: Curves.easeInOut,
                secondCurve: Curves.easeInOut,
                sizeCurve: Curves.easeInOut,
              ),
            ],
          ),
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
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.mediumImpact();
                setState(() {
                  _isExpanded = !_isExpanded;
                  if (_isExpanded && isCompleted) {
                    _confettiController.play();
                  }
                });
              },
              borderRadius: BorderRadius.circular(24),
              child: cardChild,
            ),
          ),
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
            child: Icon(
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
                Icons.check_circle_rounded,
                color: Colors.greenAccent,
                size: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderContent(
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.milestone.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            height: 1.25,
            letterSpacing: 0.1,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.milestone.timeText,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isCompleted ? Colors.greenAccent : Colors.white70,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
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
    );
  }

  Widget _buildCompactStatusTag(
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
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.20),
          width: 0.8,
        ),
      ),
      child: AnimatedRotation(
        turns: _isExpanded ? 0.5 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: Icon(
          isLocked ? Icons.lock_outline_rounded : Icons.keyboard_arrow_down_rounded,
          color: Colors.white70,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildExpandedContent(
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
  ) {
    final stats = ref.watch(quitStatsProvider).value;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.milestone.description,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white54,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          _buildProgressBar(isCompleted ? Colors.greenAccent : Colors.cyanAccent),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                "%${(widget.progress * 100).toInt()}",
                style: GoogleFonts.jetBrainsMono(
                  color: isCompleted ? Colors.greenAccent : Colors.cyanAccent,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              if (!isCompleted && stats != null)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _buildRemainingTimeWidget(stats, Colors.cyanAccent),
                    ),
                  ),
                )
              else
                const Spacer(),
              const SizedBox(width: 8),
              Text(
                isCompleted ? "TAMAMLANDI" : (isInProgress ? "DEVAM EDİYOR" : "KİLİTLİ"),
                style: GoogleFonts.plusJakartaSans(
                  color: isCompleted ? Colors.greenAccent : Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          if (isCompleted) ...[
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 46),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showShareDialog(),
                  icon: const Icon(
                    Icons.share_rounded,
                    size: 18,
                    color: Colors.greenAccent,
                  ),
                  label: Text(
                    "BAŞARIYI PAYLAŞ",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Colors.greenAccent,
                      width: 1.5,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar(Color activeColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: widget.progress.clamp(0.0, 1.0),
        minHeight: 8,
        backgroundColor: activeColor.withOpacity(0.15),
        valueColor: AlwaysStoppedAnimation<Color>(activeColor),
      ),
    );
  }

  Widget _buildRemainingTimeWidget(QuitStats stats, Color accentColor) {
    final Duration elapsed = stats.duration;
    final Duration target = widget.milestone.targetDuration;
    final Duration remaining = target - elapsed;

    if (remaining.isNegative || remaining.inSeconds <= 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.greenAccent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          "TAMAMLANDI",
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.greenAccent,
          ),
        ),
      );
    }

    final int days = remaining.inDays;
    final int hours = remaining.inHours % 24;
    final int minutes = remaining.inMinutes % 60;
    final int seconds = remaining.inSeconds % 60;

    String countdownText;
    if (days > 0) {
      countdownText = "${days}g ${hours.toString().padLeft(2, '0')}s ${minutes.toString().padLeft(2, '0')}dk kaldı";
    } else if (hours > 0) {
      countdownText = "${hours.toString().padLeft(2, '0')}s ${minutes.toString().padLeft(2, '0')}dk ${seconds.toString().padLeft(2, '0')}sn kaldı";
    } else if (minutes > 0) {
      countdownText = "${minutes.toString().padLeft(2, '0')}dk ${seconds.toString().padLeft(2, '0')}sn kaldı";
    } else {
      countdownText = "${seconds}sn kaldı";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: accentColor.withOpacity(0.30),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 12,
            color: accentColor,
          ),
          const SizedBox(width: 4),
          Text(
            countdownText,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: accentColor,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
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
                                    "ZeroSmoke",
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
                              final File file = File('${tempDir.path}/zerosmoke_success_${DateTime.now().millisecondsSinceEpoch}.png');
                              await file.writeAsBytes(pngBytes);

                              if (!context.mounted) return;
                              Navigator.pop(context);

                              await Share.shareXFiles(
                                [XFile(file.path)],
                                text: "ZeroSmoke ile '$milestoneTitle' ($milestoneSubtitle) biyolojik iyileşme başarısını kazandım! 🚀",
                              );
                            } catch (e) {
                              debugPrint("Error sharing image: $e");
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Paylaşım hatası: $e"),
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
