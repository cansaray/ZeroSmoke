import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';

import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../sharing/presentation/widgets/share_story_widget.dart';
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool isCompleted = widget.progress >= 1.0;
    final bool isInProgress = widget.progress > 0.0 && widget.progress < 1.0;
    final bool isLocked = widget.progress == 0.0;

    final DayCycleTheme dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;

    // WCAG Compliant Emerald for completed states in light phase
    final Color completedColor = isLight ? const Color(0xFF047857) : const Color(0xFF10B981);

    final Color statusColor = isCompleted 
        ? completedColor
        : (widget.isFocus ? Colors.blueAccent : Colors.redAccent);

    // Ana Ekran (Dashboard) için borderless / gömülü ve sadeleştirilmiş görünüm
    if (widget.isDashboardView) {
      final Color subtextColor = isCompleted
          ? completedColor
          : dayCycleTheme.textSecondary;

      final Color titleColor = dayCycleTheme.textPrimary;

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
                _buildIconStack(colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme, completedColor),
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
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.milestone.timeText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: subtextColor,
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
    final Color cardBgColor = dayCycleTheme.glassCardColor;

    final Border cardBorder = isCompleted
        ? Border.all(color: completedColor.withValues(alpha: 0.45))
        : (isInProgress
            ? Border.all(color: dayCycleTheme.accentColor, width: 1.4)
            : Border.all(color: dayCycleTheme.glassBorderColor, width: 0.8));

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
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ];

    Widget cardChild = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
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
                  _buildIconStack(colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme, completedColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildHeaderContent(theme, colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme, completedColor),
                  ),
                  const SizedBox(width: 8),
                  _buildCompactStatusTag(isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme, completedColor),
                ],
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(height: 0, width: double.infinity),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _buildExpandedContent(theme, colorScheme, isCompleted, isInProgress, isLocked, statusColor, dayCycleTheme, completedColor),
                ),
                crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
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
    ColorScheme colorScheme,
    bool isCompleted,
    bool isInProgress,
    bool isLocked,
    Color statusColor,
    DayCycleTheme dayCycleTheme,
    Color completedColor,
  ) {
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color activeRingColor = isCompleted
        ? completedColor
        : (isLight ? const Color(0xFF0369A1) : dayCycleTheme.accentColor);
    final Color iconColor = isCompleted
        ? completedColor
        : (isLight ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0));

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
                  ? completedColor.withValues(alpha: 0.18)
                  : (isLight
                      ? Colors.white.withValues(alpha: 0.50)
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

        if (isCompleted)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              decoration: BoxDecoration(
                color: isLight ? Colors.white : Colors.black,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(1),
              child: Icon(
                Icons.check_circle_rounded,
                color: completedColor,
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
    Color completedColor,
  ) {
    final Color titleColor = dayCycleTheme.textPrimary;
    final Color subtextColor = isCompleted
        ? completedColor
        : dayCycleTheme.textSecondary;

    final Color percentColor = isCompleted
        ? completedColor
        : (dayCycleTheme.isLightPhase ? const Color(0xFF0369A1) : dayCycleTheme.accentColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.milestone.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            height: 1.25,
            letterSpacing: 0.1,
            color: titleColor,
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
                fontWeight: FontWeight.w800,
                color: subtextColor,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: percentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: percentColor.withValues(alpha: 0.35),
                  width: 0.8,
                ),
              ),
              child: Text(
                "%${(widget.progress * 100).toInt()}",
                style: GoogleFonts.jetBrainsMono(
                  color: percentColor,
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
    DayCycleTheme dayCycleTheme,
    Color completedColor,
  ) {
    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: completedColor.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(
            color: completedColor.withValues(alpha: 0.35),
            width: 0.8,
          ),
        ),
        child: Icon(
          Icons.check_circle_rounded,
          color: completedColor,
          size: 18,
        ),
      );
    }

    final bool isLight = dayCycleTheme.isLightPhase;
    final Color tagColor = isLight ? const Color(0xFF475569) : Colors.white70;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: tagColor.withValues(alpha: isLight ? 0.12 : 0.18),
        shape: BoxShape.circle,
        border: Border.all(
          color: tagColor.withValues(alpha: isLight ? 0.35 : 0.40),
          width: 0.8,
        ),
      ),
      child: AnimatedRotation(
        turns: _isExpanded ? 0.5 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: Icon(
          isLocked ? Icons.lock_outline_rounded : Icons.keyboard_arrow_down_rounded,
          color: tagColor,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildBiologicalHighlightChip(String text, DayCycleTheme theme) {
    final bool isLight = theme.isLightPhase;
    final Color chipBorderColor = isLight ? const Color(0xFF0369A1) : theme.accentColor;
    final Color chipTextColor = theme.textPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
            size: 14,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: chipTextColor,
              ),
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
    Color completedColor,
  ) {
    final stats = ref.watch(quitStatsProvider).value;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBiologicalHighlightChip("${l10n.biologicalTarget}: ${widget.milestone.title}", dayCycleTheme),
        const SizedBox(height: 10),
        Text(
          widget.milestone.description,
          style: GoogleFonts.plusJakartaSans(
            color: dayCycleTheme.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        _buildProgressBar(colorScheme, isCompleted ? completedColor : dayCycleTheme.accentColor),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              "%${(widget.progress * 100).toInt()}",
              style: GoogleFonts.jetBrainsMono(
                color: isCompleted ? completedColor : dayCycleTheme.accentColor,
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
                    child: _buildRemainingTimeWidget(stats, dayCycleTheme.accentColor),
                  ),
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: 8),
            Text(
              isCompleted ? "TAMAMLANDI" : (isInProgress ? "DEVAM EDİYOR" : "KİLİTLİ"),
              style: GoogleFonts.plusJakartaSans(
                color: isCompleted ? completedColor : dayCycleTheme.textSecondary,
                fontWeight: FontWeight.w800,
                fontSize: 10,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showShareDialog(),
              icon: const Icon(Icons.share_rounded, size: 18),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "BAŞARIYI PAYLAŞ",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted ? completedColor : dayCycleTheme.accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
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
        value: widget.progress.clamp(0.0, 1.0),
        minHeight: 8,
        backgroundColor: activeColor.withValues(alpha: 0.15),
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
          color: accentColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          "TAMAMLANDI",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: accentColor,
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
        color: accentColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.30),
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
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showShareDialog() {
    final stats = ref.watch(quitStatsProvider).value;
    if (stats == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ShareStoryWidget(
        quote: "${widget.milestone.title} - ${widget.milestone.timeText}",
        backgroundUrl: "https://images.unsplash.com/photo-1507525428034-b723cf961d3e",
        lifeRegained: "${stats.lifeRegainedMinutes.toStringAsFixed(0)} dk",
      ),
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
