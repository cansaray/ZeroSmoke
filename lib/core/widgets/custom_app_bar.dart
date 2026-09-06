import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../navigation/navigation_provider.dart';
import 'dynamic_background_wrapper.dart';
import '../../features/dashboard/presentation/screens/main_navigation_screen.dart';
import '../../features/dashboard/presentation/providers/stats_provider.dart';
import '../../features/dashboard/presentation/providers/streak_provider.dart';
import '../../features/dashboard/presentation/providers/focus_provider.dart';

class CustomAppBar extends ConsumerStatefulWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool showLogo;
  final ScrollController? scrollController;

  const CustomAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.centerTitle = false,
    this.titleStyle,
    this.subtitleStyle,
    this.showLogo = false,
    this.scrollController,
  });

  @override
  ConsumerState<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends ConsumerState<CustomAppBar> with TickerProviderStateMixin {
  late AnimationController _prismController;
  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _prismController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _prismController.dispose();
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playVoiceMotivation() async {
    HapticFeedback.mediumImpact();
    await _audioPlayer.play(AssetSource('audio/success.mp3'));
  }

  Widget? _buildAchievementBadge(int days) {
    if (days < 7) return null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: days >= 30 ? Colors.amber.withOpacity(0.2) : Colors.blueGrey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: days >= 30 ? Colors.amberAccent : Colors.blueGrey,
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (days >= 30) ...[
            const Icon(Icons.stars_rounded, color: Colors.amberAccent, size: 10),
            const SizedBox(width: 4),
          ],
          Text(
            days >= 30 ? "Usta" : "Sadık",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: days >= 30 ? Colors.amberAccent : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakBadge(int streak) {
    Color streakColor;
    if (streak >= 100) {
      streakColor = Colors.amberAccent;
    } else if (streak >= 30) {
      streakColor = Colors.cyanAccent;
    } else if (streak >= 7) {
      streakColor = Colors.purpleAccent;
    } else {
      streakColor = Colors.orangeAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: streakColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: streakColor.withOpacity(0.5), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, color: streakColor, size: 12),
          const SizedBox(width: 2),
          Text(
            "$streak",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: streakColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    final int currentIndex = ref.watch(navigationIndexProvider);
    final stats = ref.watch(quitStatsProvider).value;
    final days = stats?.duration.inDays ?? 0;
    final streak = ref.watch(streakProvider);
    final isFocusMode = ref.watch(isFocusModeProvider);

    final bgScope = DynamicBackgroundScope.of(context);
    final Color bgColor = bgScope?.primaryColor ?? Colors.black;
    final Color adaptiveTextColor = getAdaptiveTextColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;

    if (isFocusMode && widget.showLogo) {
      return const SizedBox.shrink(); 
    }

    final List<Color> prismColors = isLight
        ? <Color>[
            adaptiveTextColor,
            const Color(0xFF006064),
            const Color(0xFF1B5E20),
            const Color(0xFFE65100),
            adaptiveTextColor,
          ]
        : const <Color>[
            Colors.white,
            Color(0xFFFFD700),
            Color(0xFF00E5FF),
            Color(0xFF69F0AE),
            Colors.white,
          ];

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: AppBar(
                systemOverlayStyle: isLight ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                centerTitle: widget.centerTitle,
                leading: widget.leading ??
                    ((canPop || currentIndex != 0)
                        ? IconButton(
                            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: adaptiveTextColor),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              if (canPop) {
                                Navigator.of(context).pop();
                              } else {
                                ref.read(navigationIndexProvider.notifier).state = 0;
                              }
                            },
                          )
                        : null),
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.showLogo) ...[
                      GestureDetector(
                        onDoubleTap: _playVoiceMotivation,
                        child: AnimatedBuilder(
                          animation: _prismController,
                          builder: (context, child) {
                            final double v = _prismController.value;
                            return ShaderMask(
                              shaderCallback: (Rect bounds) => LinearGradient(
                                colors: prismColors,
                                stops: const <double>[0.0, 0.25, 0.5, 0.75, 1.0],
                                begin: Alignment(-2.0 + (v * 4.0), -1.0),
                                end: Alignment(-1.0 + (v * 4.0), 1.0),
                              ).createShader(bounds),
                              child: Icon(
                                Icons.air_rounded,
                                color: adaptiveTextColor,
                                size: 26,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: AnimatedBuilder(
                            animation: _prismController,
                            builder: (context, child) {
                              final double v = _prismController.value;
                              return ShaderMask(
                                shaderCallback: (Rect bounds) => LinearGradient(
                                  colors: prismColors,
                                  stops: const <double>[0.0, 0.25, 0.5, 0.75, 1.0],
                                  begin: Alignment(-2.0 + (v * 4.0), -1.0),
                                  end: Alignment(-1.0 + (v * 4.0), 1.0),
                                ).createShader(bounds),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: widget.titleStyle ??
                                        GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 19,
                                          color: adaptiveTextColor,
                                          letterSpacing: 0.5,
                                        ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        if (widget.showLogo) ...[
                          const SizedBox(width: 8),
                          if (days >= 7) _buildAchievementBadge(days)!,
                          if (streak >= 3) ...[
                            const SizedBox(width: 8),
                            _buildStreakBadge(streak),
                          ],
                        ],
                      ],
                    ),
                  ],
                ),
                actions: [
                  if (widget.actions != null) ...widget.actions!,
                  if (!canPop)
                    IconButton(
                      icon: Icon(Icons.menu_rounded, size: 28, color: adaptiveTextColor),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        MainNavigationScreen.scaffoldKey.currentState?.openEndDrawer();
                      },
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          IgnorePointer(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                colors: const [Colors.amber, Colors.white, Colors.orange],
                numberOfParticles: 20,
                gravity: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
