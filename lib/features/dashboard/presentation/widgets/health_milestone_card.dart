import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';

import '../../../../core/providers/haptic_provider.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../sharing/presentation/widgets/share_story_widget.dart';
import '../../models/health_milestone.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_provider.dart';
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool isCompleted = widget.progress >= 1.0;
    final bool isInProgress = widget.progress > 0.0 && widget.progress < 1.0;
    final bool isLocked = widget.progress == 0.0;

    final Color statusColor = isCompleted 
        ? const Color(0xFF10B981)
        : (widget.isFocus ? Colors.blueAccent : Colors.redAccent);

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    // Ana Ekran (Dashboard) için borderless / gömülü ve sadeleştirilmiş görünüm
    if (widget.isDashboardView) {
      final Color subtextColor = isCompleted
          ? const Color(0xFF10B981)
          : (dayCycleTheme.isLightPhase ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0));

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
                _buildIconStack(colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        widget.milestone.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          height: 1.2,
                          color: dayCycleTheme.textPrimary,
                          shadows: [
                            Shadow(
                              color: dayCycleTheme.isLightPhase ? Colors.white24 : Colors.black87,
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.milestone.timeText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: subtextColor,
                          shadows: [
                            Shadow(
                              color: dayCycleTheme.isLightPhase ? Colors.white24 : Colors.black54,
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: subtextColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: subtextColor.withValues(alpha: 0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    "%${(widget.progress * 100).toInt()}",
                    style: GoogleFonts.jetBrainsMono(
                      color: subtextColor,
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

    // Three-State Glassmorphic Styling for Dedicated Health Screen List View
    final Color cardBgColor = isCompleted
        ? const Color(0xFF10B981).withValues(alpha: 0.15)
        : (isInProgress
            ? dayCycleTheme.accentColor.withValues(alpha: 0.18)
            : Colors.black.withValues(alpha: 0.35));

    final Border cardBorder = isCompleted
        ? Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.45))
        : (isInProgress
            ? Border.all(color: dayCycleTheme.accentColor, width: 1.4)
            : Border.all(color: dayCycleTheme.textSecondary.withValues(alpha: 0.18), width: 0.8));

    final List<BoxShadow> cardShadows = isInProgress
        ? <BoxShadow>[
            BoxShadow(
              color: dayCycleTheme.accentColor.withValues(alpha: 0.35),
              blurRadius: 18,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.30),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
        : <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ];

    Widget cardChild = Container(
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
              _buildIconStack(colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme),
              const SizedBox(width: 14),
              Expanded(
                child: _buildHeaderContent(theme, colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme),
              ),
              const SizedBox(width: 8),
              _buildCompactStatusTag(isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme),
            ],
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(height: 0, width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _buildExpandedContent(theme, colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme),
            ),
            crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );

    if (isLocked) {
      cardChild = Opacity(opacity: 0.55, child: cardChild);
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
    ColorScheme colorScheme,
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
    DayCycleTheme dayCycleTheme,
  ) {
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color activeRingColor = isCompleted
        ? const Color(0xFF10B981)
        : (isLight ? const Color(0xFF0F766E) : dayCycleTheme.accentColor);
    final Color iconColor = isCompleted
        ? const Color(0xFF10B981)
        : (isLight ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0));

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
            trackColor: isLight ? Colors.black.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.12),
          ),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF10B981).withValues(alpha: 0.22)
                  : (isLight
                      ? Colors.white.withValues(alpha: 0.40)
                      : Colors.black.withValues(alpha: 0.40)),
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

        // Small checkmark badge near icon for Completed items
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
                color: Color(0xFF10B981),
                size: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderContent(
    ThemeData theme,
    ColorScheme colorScheme,
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
    DayCycleTheme dayCycleTheme,
  ) {
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color subtextColor = isCompleted
        ? const Color(0xFF10B981)
        : (isLight ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.milestone.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            height: 1.25,
            letterSpacing: 0.1,
            color: dayCycleTheme.textPrimary,
            shadows: [
              Shadow(
                color: isLight ? Colors.white24 : Colors.black87,
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.milestone.timeText,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: subtextColor,
            shadows: [
              Shadow(
                color: isLight ? Colors.white24 : Colors.black54,
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompactStatusTag(
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
    DayCycleTheme dayCycleTheme,
  ) {
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color tagColor = isCompleted
        ? const Color(0xFF10B981)
        : (isLight ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0));

    final String tagText = isCompleted
        ? "TAMAMLANDI"
        : (isInProgress ? "%${(widget.progress * 100).toInt()}" : "KİLİTLİ");

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tagColor.withValues(alpha: isLight ? 0.12 : 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: tagColor.withValues(alpha: isLight ? 0.35 : 0.40),
          width: 0.8,
        ),
      ),
      child: Text(
        tagText,
        style: GoogleFonts.jetBrainsMono(
          color: tagColor,
          fontWeight: FontWeight.w900,
          fontSize: 10.5,
          shadows: [
            Shadow(
              color: isLight ? Colors.white24 : Colors.black54,
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBiologicalHighlightChip(String text, DayCycleTheme theme) {
    final bool isLight = theme.isLightPhase;
    final Color chipBorderColor = isLight ? const Color(0xFF0F766E) : theme.accentColor;
    final Color chipTextColor = isLight ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: chipBorderColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: chipBorderColor.withValues(alpha: 0.45),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_rounded,
            color: chipBorderColor,
            size: 13,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: chipTextColor,
              shadows: const [
                Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(0, 1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(
    ThemeData theme,
    ColorScheme colorScheme,
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
    DayCycleTheme dayCycleTheme,
  ) {
    final stats = ref.watch(quitStatsProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBiologicalHighlightChip("Kazanım: ${widget.milestone.title}", dayCycleTheme),
        const SizedBox(height: 10),
        Text(
          widget.milestone.description,
          style: GoogleFonts.plusJakartaSans(
            color: dayCycleTheme.textSecondary,
            fontSize: 13,
            height: 1.5,
            shadows: const [
              Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(0, 1)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildProgressBar(colorScheme, isCompleted ? const Color(0xFF69F0AE) : dayCycleTheme.accentColor),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              "%${(widget.progress * 100).toInt()}",
              style: GoogleFonts.jetBrainsMono(
                color: isCompleted ? const Color(0xFF69F0AE) : dayCycleTheme.accentColor,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
            if (!isCompleted && stats != null)
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _buildRemainingTimeWidget(stats, dayCycleTheme.accentColor),
                  ),
                ),
              )
            else
              const Spacer(),
            Text(
              isCompleted ? "TAMAMLANDI" : (isInProgress ? "DEVAM EDİYOR" : "KİLİTLİ"),
              style: GoogleFonts.plusJakartaSans(
                color: isCompleted ? const Color(0xFF69F0AE) : dayCycleTheme.textSecondary,
                fontWeight: FontWeight.w800,
                fontSize: 10,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Share Action Button in Expanded View
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            onPressed: () => _showShareDialog(),
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text(
              "BAŞARIYI PAYLAŞ",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted ? const Color(0xFF69F0AE) : dayCycleTheme.accentColor,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(ColorScheme colorScheme, Color activeColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: widget.progress,
        minHeight: 8,
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        valueColor: AlwaysStoppedAnimation<Color>(activeColor),
      ),
    );
  }

  Widget _buildRemainingTimeWidget(QuitStats stats, Color statusColor) {
    final Duration remaining = widget.milestone.duration - stats.duration;
    if (remaining <= Duration.zero) return const SizedBox.shrink();

    String formatted = "";
    if (remaining.inDays > 0) {
      formatted = "${remaining.inDays}g ${remaining.inHours % 24}s ${remaining.inMinutes % 60}dk";
    } else if (remaining.inHours > 0) {
      formatted = "${remaining.inHours}s ${remaining.inMinutes % 60}dk ${remaining.inSeconds % 60}sn";
    } else if (remaining.inMinutes > 0) {
      formatted = "${remaining.inMinutes}dk ${remaining.inSeconds % 60}sn";
    } else {
      formatted = "${remaining.inSeconds}sn";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withValues(alpha: 0.35), width: 0.8),
      ),
      child: Text(
        formatted,
        style: GoogleFonts.jetBrainsMono(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }

  void _showShareDialog() {
    final metrics = ref.read(quitStatsProvider).value;
    if (metrics == null) return;

    ref.read(hapticProvider).medium();

    ref.read(willpowerPointsNotifierProvider.notifier).addPoints(
      WillpowerCategory.sharing, 
      15, 
      "${widget.milestone.title} başarısı paylaşıldı"
    );

    final points = ref.read(willpowerPointsNotifierProvider);
    final String levelName = _getWillpowerLevel(points);

    String selectedUrl = "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?q=80&w=1920&auto=format&fit=crop";
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShareStoryWidget(
                quote: "${widget.milestone.title} iyileşmesi tamamlandı! 🚭", 
                backgroundUrl: selectedUrl,
                lifeRegained: widget.milestone.timeText,
                willpowerLevel: levelName,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _getWillpowerLevel(int points) {
    if (points >= 1000) return "Efsane";
    if (points >= 500) return "Usta";
    if (points >= 250) return "Sadık";
    if (points >= 100) return "Savaşçı";
    return "Çırak";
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
    final double radius = (size.width / 2) + 2;
    final Offset center = Offset(size.width / 2, size.height / 2);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final Paint activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IconProgressGlowRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.activeColor != activeColor;
  }
}
