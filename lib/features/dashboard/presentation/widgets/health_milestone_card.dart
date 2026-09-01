import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/health_milestone.dart';
import 'particle_painter.dart';
import '../screens/health_gains_screen.dart';

class HealthMilestoneCard extends StatefulWidget {
  final HealthMilestone milestone;
  final double progress;
  final VoidCallback onTap;

  const HealthMilestoneCard({
    super.key,
    required this.milestone,
    required this.progress,
    required this.onTap,
  });

  @override
  State<HealthMilestoneCard> createState() => _HealthMilestoneCardState();
}

class _HealthMilestoneCardState extends State<HealthMilestoneCard> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool isAchieved = widget.progress == 1.0;
    final double scrollOffset = ScrollOffsetProvider.of(context);

    // Perspective (Tilt) calculation based on scroll offset from InheritedWidget
    final double tilt = (scrollOffset * 0.0001).clamp(-0.02, 0.02);

    return Semantics(
      label: "${widget.milestone.title} iyileşmesi, süre: ${widget.milestone.timeText}, ilerleme: %${(widget.progress * 100).toInt()}",
      button: true,
      child: RepaintBoundary(
        child: Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(tilt),
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    widget.onTap();
                  },
                  borderRadius: BorderRadius.circular(28),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isAchieved 
                          ? colorScheme.primary.withValues(alpha: 0.15) 
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isAchieved 
                            ? colorScheme.primary.withValues(alpha: 0.3) 
                            : Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _buildIconColumn(colorScheme, isAchieved),
                        const SizedBox(width: 20),
                        Expanded(child: _buildContent(theme, colorScheme, isAchieved)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconColumn(ColorScheme colorScheme, bool isAchieved) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            if (isAchieved)
              RepaintBoundary(
                child: CustomPaint(
                  painter: ParticlePainter(
                    animation: _particleController,
                    color: colorScheme.primary,
                  ),
                  child: const SizedBox(width: 60, height: 60),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isAchieved 
                    ? colorScheme.primary.withValues(alpha: 0.2) 
                    : Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                boxShadow: [
                  if (isAchieved)
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.2),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Icon(
                widget.milestone.icon,
                color: isAchieved ? colorScheme.primary : Colors.white.withValues(alpha: 0.4),
                size: 26,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            _getCategory(widget.milestone.title),
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 8,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  String _getCategory(String title) {
    if (title.contains("Kalp") || title.contains("Nabız") || title.contains("Felç")) return "KARDİYO";
    if (title.contains("Akciğer") || title.contains("Nefes") || title.contains("Oksijen") || title.contains("Bronş")) return "SOLUNUM";
    if (title.contains("Tat") || title.contains("Koku") || title.contains("Fiziksel")) return "GENEL";
    return "SAĞLIK";
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme, bool isAchieved) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.milestone.title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.milestone.timeText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isAchieved ? colorScheme.primary : Colors.white.withValues(alpha: 0.4),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              "${(widget.progress * 100).toInt()}%",
              style: theme.textTheme.labelMedium?.copyWith(
                color: isAchieved ? colorScheme.primary : Colors.white.withValues(alpha: 0.5),
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          widget.milestone.description,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.7),
            height: 1.5,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 20),
        _buildProgressBar(colorScheme),
      ],
    );
  }

  Widget _buildProgressBar(ColorScheme colorScheme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: <Widget>[
            Container(
              height: 8,
              width: constraints.maxWidth,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                final progressBar = AnimatedContainer(
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.elasticOut,
                  height: 8,
                  width: constraints.maxWidth * widget.progress,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: <BoxShadow>[
                      if (widget.progress > 0)
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                );

                if (widget.progress >= 1.0) return progressBar;

                return ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary.withValues(alpha: 0.8),
                        Colors.white,
                        colorScheme.primary.withValues(alpha: 0.8),
                      ],
                      stops: [
                        (_glowController.value - 0.2).clamp(0.0, 1.0),
                        _glowController.value,
                        (_glowController.value + 0.2).clamp(0.0, 1.0),
                      ],
                    ).createShader(bounds);
                  },
                  child: progressBar,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
