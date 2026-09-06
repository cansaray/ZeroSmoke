import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/health_milestone.dart';
import 'particle_painter.dart';
import '../screens/health_gains_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/performance/performance_provider.dart';
import '../providers/stats_provider.dart';
import '../../../sharing/presentation/widgets/share_story_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/haptic_provider.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../providers/willpower_provider.dart';

import 'package:confetti/confetti.dart';

class HealthMilestoneCard extends ConsumerStatefulWidget {
  final HealthMilestone milestone;
  final double progress;
  final VoidCallback onTap;
  final bool initiallyExpanded;
  final bool isFocus;

  const HealthMilestoneCard({
    super.key,
    required this.milestone,
    required this.progress,
    required this.onTap,
    this.initiallyExpanded = false,
    this.isFocus = false,
  });

  @override
  ConsumerState<HealthMilestoneCard> createState() => _HealthMilestoneCardState();
}

class _HealthMilestoneCardState extends ConsumerState<HealthMilestoneCard> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _particleController;
  late AnimationController _rippleController;
  late ConfettiController _confettiController;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _glowController.dispose();
    _particleController.dispose();
    _rippleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool isAchieved = widget.progress == 1.0;
    final Color statusColor = isAchieved 
        ? Colors.greenAccent 
        : (widget.isFocus ? Colors.blueAccent : Colors.redAccent);
    
    final double scrollOffset = ScrollOffsetProvider.of(context);
    final perfState = ref.watch(performanceProvider);
    final double blurSigma = 15.0 * perfState.blurFactor;

    // Perspective (Tilt) calculation based on scroll offset from InheritedWidget
    final double tilt = (scrollOffset * 0.0001).clamp(-0.02, 0.02);

    final bgScope = DynamicBackgroundScope.of(context);
    final Color bgColor = bgScope?.primaryColor ?? Colors.black;
    final Color adaptiveGlass = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;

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
                    child: Stack(
                      children: <Widget>[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOutQuart,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: isAchieved 
                                ? adaptiveGlass.withOpacity((adaptiveGlass.opacity * 1.3).clamp(0.0, 1.0))
                                : adaptiveGlass,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.2),
                              width: 0.5,
                            ),
                            gradient: isAchieved 
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      adaptiveGlass,
                                      Colors.amber.withOpacity(0.15),
                                      adaptiveGlass,
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: <Widget>[
                                  _buildIconStack(colorScheme, isAchieved, statusColor),
                                  const SizedBox(width: 16),
                                  Expanded(child: _buildHeaderContent(theme, colorScheme, isAchieved, statusColor)),
                                  const SizedBox(width: 8),
                                  _ActionRow(
                                    isAchieved: isAchieved,
                                    isExpanded: _isExpanded,
                                    statusColor: statusColor,
                                    milestone: widget.milestone,
                                    progress: widget.progress,
                                    onShareTap: _showShareDialog,
                                    onShareLongPress: _showSpeedDialMenu,
                                  ),
                                ],
                              ),
                              AnimatedCrossFade(
                                firstChild: const SizedBox(height: 0, width: double.infinity),
                                secondChild: Padding(
                                  padding: const EdgeInsets.only(top: 20),
                                  child: _buildExpandedContent(theme, colorScheme, isAchieved, statusColor),
                                ),
                                crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                duration: const Duration(milliseconds: 300),
                              ),
                            ],
                          ),
                        ),

                        // Rhythmic Emerald Green Shimmer Sheen for 100% Completed Cards (3s Loop)
                        if (isAchieved)
                          RepaintBoundary(child: _build3SecEmeraldShimmerSheen()),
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

  void _showSpeedDialMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.9),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "HIZLI PAYLAŞ",
              style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSpeedDialItem(
                  icon: Icons.copy_rounded,
                  label: "Kopyala",
                  color: Colors.amberAccent,
                  onTap: () => _handleQuickCopy(),
                ),
                _buildSpeedDialItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: "WhatsApp",
                  color: const Color(0xFF25D366),
                  onTap: () => _handleQuickShare("WhatsApp"),
                ),
                _buildSpeedDialItem(
                  icon: Icons.camera_alt_outlined,
                  label: "Instagram",
                  color: const Color(0xFFE4405F),
                  onTap: () => _handleQuickShare("Instagram"),
                ),
                _buildSpeedDialItem(
                  icon: Icons.close_rounded,
                  label: "X",
                  color: Colors.white,
                  onTap: () => _handleQuickShare("X"),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _handleQuickCopy() {
    Navigator.pop(context);
    HapticFeedback.mediumImpact();
    
    final text = "${widget.milestone.title}: ${widget.milestone.description}\nSüre: ${widget.milestone.timeText} #ZeroSmoke";
    Clipboard.setData(ClipboardData(text: text));

    ref.read(willpowerPointsNotifierProvider.notifier).addPoints(
      WillpowerCategory.sharing, 
      5, 
      "Metin kopyalandı"
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Başarı metni panoya kopyalandı!")),
    );
  }

  Widget _buildSpeedDialItem({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
      ],
    );
  }

  void _handleQuickShare(String platform) {
    Navigator.pop(context);
    HapticFeedback.mediumImpact();
    
    // Award points
    ref.read(willpowerPointsNotifierProvider.notifier).addPoints(
      WillpowerCategory.sharing, 
      10, 
      "$platform hızlı paylaşımı"
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$platform ile paylaşılıyor...")),
    );
    
    _showShareDialog();
  }

  void _showShareDialog() {
    final metrics = ref.read(quitStatsProvider).value;
    if (metrics == null) return;

    ref.read(hapticProvider).medium();

    // Award Willpower Points for sharing
    ref.read(willpowerPointsNotifierProvider.notifier).addPoints(
      WillpowerCategory.sharing, 
      15, 
      "${widget.milestone.title} başarısı paylaşıldı"
    );

    final points = ref.read(willpowerPointsNotifierProvider);
    final String levelName = _getWillpowerLevel(points);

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
                willpowerLevel: levelName,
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
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Hikayede Paylaşım Başlatıldı! 📸"),
                                  backgroundColor: Color(0xFF00E5FF),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(Icons.share_rounded, size: 16),
                            label: const Text("HİKAYEDE PAYLAŞ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Başarı Görseli Galeriye Kaydedildi! 🖼️"),
                                  backgroundColor: Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(Icons.download_rounded, size: 16, color: Colors.white),
                            label: const Text("GÖRSELİ KAYDET", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white30, width: 0.8),
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      ],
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

  String _getWillpowerLevel(int points) {
    if (points >= 1000) return "Efsane";
    if (points >= 500) return "Usta";
    if (points >= 250) return "Sadık";
    if (points >= 100) return "Savaşçı";
    return "Çırak";
  }

  Widget _buildIconStack(ColorScheme colorScheme, bool isAchieved, Color statusColor) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (isAchieved)
          RepaintBoundary(
            child: CustomPaint(
              painter: RadialParticlePainter(
                animation: _particleController,
                color: statusColor,
              ),
              child: const SizedBox(width: 48, height: 48),
            ),
          ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: statusColor.withOpacity(0.2),
            ),
          ),
          child: Icon(
            widget.milestone.icon,
            color: isAchieved ? statusColor : Colors.white24,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _build3SecEmeraldShimmerSheen() {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _glowController,
          builder: (BuildContext context, Widget? child) {
            final double animValue = _glowController.value;
            final double shimmerPos = Curves.easeInOutSine.transform(animValue);

            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (Rect bounds) {
                final double width = bounds.width;
                final double startX = (shimmerPos * (width * 2.5)) - (width * 0.75);

                return const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Colors.transparent,
                    Color(0x1F69F0AE), // Emerald #69F0AE 12% opacity
                    Color(0x3D69F0AE), // Emerald #69F0AE peak sheen ~24%
                    Color(0x1F69F0AE),
                    Colors.transparent,
                  ],
                  stops: <double>[0.0, 0.4, 0.5, 0.6, 1.0],
                ).createShader(Rect.fromLTWH(startX, 0, width, bounds.height));
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTrailingProgressAndRemainingTime(double progress, String timeText, bool isAchieved, Color statusColor) {
    final int percentInt = (progress * 100).toInt();
    final Color ringColor = isAchieved
        ? const Color(0xFF69F0AE)
        : Color.lerp(Colors.white38, const Color(0xFF69F0AE), progress)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 2.2,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(ringColor),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          "%$percentInt",
          style: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: ringColor,
          ),
        ),
        if (timeText.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              "•",
              style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 10),
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                timeText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: statusColor.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ],
        if (isAchieved) ...<Widget>[
          const SizedBox(width: 6),
          const _GoldCrownSparkleBadge(),
        ],
      ],
    );
  }

  Widget _buildHeaderContent(ThemeData theme, ColorScheme colorScheme, bool isAchieved, Color statusColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.milestone.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            height: 1.25,
            letterSpacing: 0.1,
            color: isAchieved ? Colors.white : Colors.white.withValues(alpha: 0.95),
          ),
        ),
        const SizedBox(height: 6),
        _buildTrailingProgressAndRemainingTime(widget.progress, widget.milestone.timeText, isAchieved, statusColor),
      ],
    );
  }

  Widget _buildExpandedContent(ThemeData theme, ColorScheme colorScheme, bool isAchieved, Color statusColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.milestone.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white70,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        _buildProgressBar(colorScheme, statusColor),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "%${(widget.progress * 100).toInt()}",
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            if (!isAchieved)
              const Text(
                "DEVAM EDİYOR",
                style: TextStyle(
                  color: Colors.white24,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              )
            else
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.greenAccent,
                size: 16,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressBar(ColorScheme colorScheme, Color statusColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: <Widget>[
            Container(
              height: 8,
              width: constraints.maxWidth,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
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
                    color: statusColor,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: <BoxShadow>[
                      if (widget.progress > 0)
                        BoxShadow(
                          color: statusColor.withOpacity(0.4),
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
                        statusColor.withOpacity(0.8),
                        Colors.white,
                        statusColor.withOpacity(0.8),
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

class _ActionRow extends ConsumerWidget {
  final bool isAchieved;
  final bool isExpanded;
  final Color statusColor;
  final HealthMilestone milestone;
  final double progress;
  final VoidCallback onShareTap;
  final VoidCallback onShareLongPress;

  const _ActionRow({
    required this.isAchieved,
    required this.isExpanded,
    required this.statusColor,
    required this.milestone,
    required this.progress,
    required this.onShareTap,
    required this.onShareLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isAchieved) _buildCountdownTimer(theme, stats),
        if (isAchieved) ...[
          const SizedBox(width: 8),
          _buildMiniShareButton(),
        ],
        const SizedBox(width: 8),
        Icon(
          isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
          color: Colors.white24,
          size: 20,
        ),
      ],
    );
  }

  Widget _buildCountdownTimer(ThemeData theme, QuitStats? stats) {
    if (stats == null) return const SizedBox.shrink();
    final remaining = milestone.duration - stats.duration;
    if (remaining <= Duration.zero) return const SizedBox.shrink();

    String formatted;
    String secondsPart = "";
    if (remaining.inDays > 0) {
      formatted = "${remaining.inDays}g ${remaining.inHours % 24}s ${remaining.inMinutes % 60}dk";
    } else if (remaining.inHours > 0) {
      formatted = "${remaining.inHours}s ${remaining.inMinutes % 60}dk ";
      secondsPart = "${remaining.inSeconds % 60}sn";
    } else if (remaining.inMinutes > 0) {
      formatted = "${remaining.inMinutes}dk ";
      secondsPart = "${remaining.inSeconds % 60}sn";
    } else {
      formatted = "";
      secondsPart = "${remaining.inSeconds}sn";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blueAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.15)),
      ),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white.withOpacity(0.5),
            fontWeight: FontWeight.bold,
            fontSize: 9,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          children: [
            TextSpan(text: formatted),
            TextSpan(
              text: secondsPart,
              style: const TextStyle(color: Colors.cyanAccent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniShareButton() {
    return GestureDetector(
      onTap: onShareTap,
      onLongPress: onShareLongPress,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.share_outlined,
          size: 12,
          color: Colors.orangeAccent,
        ),
      ),
    );
  }
}

class _GoldCrownSparkleBadge extends StatefulWidget {
  const _GoldCrownSparkleBadge();

  @override
  State<_GoldCrownSparkleBadge> createState() => _GoldCrownSparkleBadgeState();
}

class _GoldCrownSparkleBadgeState extends State<_GoldCrownSparkleBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          // Crown Medal Core
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFD4AF37), Color(0xFFFFF176), Color(0xFFAA771C)],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.40),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(2.5),
              decoration: const BoxDecoration(
                color: Color(0xFF0D0F12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFFFFD700),
                size: 13,
              ),
            ),
          ),

          // Orbiting Micro-Sparkle Star (4-second 360-deg rotation loop)
          Positioned(
            top: -3,
            right: -3,
            child: RotationTransition(
              turns: _sparkleController,
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFFFD700),
                size: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
