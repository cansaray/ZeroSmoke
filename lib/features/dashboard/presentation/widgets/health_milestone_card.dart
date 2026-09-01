import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/health_milestone.dart';
import 'particle_painter.dart';
import '../screens/health_gains_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/performance/performance_provider.dart';
import '../providers/stats_provider.dart';
import '../../../sharing/presentation/widgets/share_story_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/haptic_provider.dart';

import 'package:confetti/confetti.dart';

class HealthMilestoneCard extends ConsumerStatefulWidget {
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
  ConsumerState<HealthMilestoneCard> createState() => _HealthMilestoneCardState();
}

class _HealthMilestoneCardState extends ConsumerState<HealthMilestoneCard> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _particleController;
  late ConfettiController _confettiController;
  bool _isExpanded = false;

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

    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _glowController.dispose();
    _particleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool isAchieved = widget.progress == 1.0;
    final double scrollOffset = ScrollOffsetProvider.of(context);
    final perfState = ref.watch(performanceProvider);
    final double blurSigma = (10 + (_isExpanded ? 5 : 0)) * perfState.blurFactor;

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
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    setState(() {
                      _isExpanded = !_isExpanded;
                      if (_isExpanded && isAchieved) {
                        _confettiController.play();
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(28),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOutQuart,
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: <Widget>[
                            _buildIconStack(colorScheme, isAchieved),
                            const SizedBox(width: 16),
                            Expanded(child: _buildHeaderContent(theme, colorScheme, isAchieved)),
                            Icon(
                              _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: Colors.white24,
                            ),
                          ],
                        ),
                        AnimatedCrossFade(
                          firstChild: const SizedBox(height: 0, width: double.infinity),
                          secondChild: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 20),
                                child: _buildExpandedContent(theme, colorScheme, isAchieved),
                              ),
                              if (isAchieved)
                                Positioned(
                                  right: 0,
                                  bottom: -10,
                                  child: _buildModernMiniShareButton(colorScheme),
                                ),
                              Align(
                                child: ConfettiWidget(
                                  confettiController: _confettiController,
                                  blastDirectionality: BlastDirectionality.explosive,
                                  colors: const [Colors.orange, Colors.amber, Colors.white],
                                  numberOfParticles: 15,
                                  gravity: 0.1,
                                ),
                              ),
                            ],
                          ),
                          crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 300),
                        ),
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

  Widget _buildModernMiniShareButton(ColorScheme colorScheme) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _showShareDialog();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.orange,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_mosaic_rounded, size: 14, color: Colors.white),
            SizedBox(width: 6),
            Text(
              "PAYLAŞ",
              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconStack(ColorScheme colorScheme, bool isAchieved) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (isAchieved)
          RepaintBoundary(
            child: CustomPaint(
              painter: RadialParticlePainter(
                animation: _particleController,
                color: colorScheme.primary,
              ),
              child: const SizedBox(width: 44, height: 44),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isAchieved 
                ? colorScheme.primary.withValues(alpha: 0.2) 
                : Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.milestone.icon,
            color: isAchieved ? colorScheme.primary : Colors.white.withValues(alpha: 0.4),
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderContent(ThemeData theme, ColorScheme colorScheme, bool isAchieved) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.milestone.title.toUpperCase(),
          style: theme.textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          widget.milestone.timeText,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isAchieved ? colorScheme.primary : Colors.white.withValues(alpha: 0.4),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }


  Widget _buildExpandedContent(ThemeData theme, ColorScheme colorScheme, bool isAchieved) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "${(widget.progress * 100).toInt()}%",
              style: theme.textTheme.titleLarge?.copyWith(
                color: isAchieved ? colorScheme.primary : Colors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _buildProgressBar(colorScheme)),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          widget.milestone.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.7),
            height: 1.5,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  void _showShareDialog() {
    final metrics = ref.read(quitStatsProvider).value;
    if (metrics == null) return;

    ref.read(hapticProvider).medium();
    final colorScheme = Theme.of(context).colorScheme;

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
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    const Text(
                      "ARKA PLANI DEĞİŞTİR",
                      style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: AppTheme.themes.values
                            .where((t) => t.backgroundImageUrl != null)
                            .map((t) => GestureDetector(
                                  onTap: () => setDialogState(() => selectedUrl = t.backgroundImageUrl!),
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selectedUrl == t.backgroundImageUrl ? colorScheme.primary : Colors.transparent,
                                        width: 2,
                                      ),
                                      image: DecorationImage(
                                        image: NetworkImage(t.backgroundImageUrl!),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Paylaşım hazır!")),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text("HİKAYEDE PAYLAŞ"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
