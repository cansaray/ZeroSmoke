import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../navigation/navigation_provider.dart';
import '../../features/dashboard/presentation/screens/main_navigation_screen.dart';
import '../../features/dashboard/presentation/providers/stats_provider.dart';
import '../../features/dashboard/presentation/providers/milestone_provider.dart';
import '../../features/dashboard/presentation/providers/streak_provider.dart';
import '../../features/dashboard/presentation/providers/focus_provider.dart';

class CustomAppBar extends ConsumerStatefulWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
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
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 15);
}

class _CustomAppBarState extends ConsumerState<CustomAppBar> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _pulseController;
  late Animation<double> _glowAnimation;
  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _glowAnimation = Tween<double>(begin: 1.0, end: 2.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.elasticOut),
    );

    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _audioPlayer = AudioPlayer();
    
    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void dispose() {
    _logoController.dispose();
    _pulseController.dispose();
    _confettiController.dispose();
    _audioPlayer.dispose();
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = widget.scrollController?.offset ?? 0;
    });
  }

  void _triggerPulse() {
    _pulseController.forward(from: 0.0);
    HapticFeedback.heavyImpact();
  }

  Future<void> _playVoiceMotivation() async {
    HapticFeedback.mediumImpact();
    // Assuming success.mp3 is our motivation audio
    await _audioPlayer.play(AssetSource('audio/success.mp3'));
  }

  String _getSmartSubtitle(QuitStats? stats, bool isCrisis) {
    if (widget.subtitle != null) return widget.subtitle!;
    if (isCrisis) return "Derin bir nefes al, bu sadece bir an.";
    
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return "Güne özgür bir nefesle başla.";
    if (hour >= 18 && hour < 23) return "Günü iradenle kazandın.";
    
    final days = stats?.duration.inDays ?? 0;
    return "$days. Gün: Özgürlüğe Doğru";
  }

  List<Color> _getTitleGradient(int days) {
    if (days >= 30) return [const Color(0xFFFFD700), const Color(0xFFFFA500)]; // Gold
    if (days >= 7) return [const Color(0xFFC0C0C0), const Color(0xFF808080)]; // Silver
    return [Colors.white, Colors.white70];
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

  Widget _buildLiveCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            "1,248 Aktif",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakBadge(int streak) {
    Color streakColor;
    if (streak >= 100) {
      streakColor = Colors.amberAccent; // Gold
    } else if (streak >= 30) {
      streakColor = Colors.cyanAccent; // Blue/Teal
    } else if (streak >= 7) {
      streakColor = Colors.purpleAccent; // Purple
    } else {
      streakColor = Colors.orangeAccent; // Standard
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

  Color _getSkyThemeColor() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 8) return Colors.orange.withOpacity(0.05); // Gün doğumu
    if (hour >= 18 && hour < 21) return Colors.deepOrange.withOpacity(0.05); // Gün batımı
    if (hour >= 21 || hour < 5) return Colors.indigo.withOpacity(0.08); // Gece
    return Colors.white.withOpacity(0.03); // Gündüz
  }

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    final int currentIndex = ref.watch(navigationIndexProvider);
    final stats = ref.watch(quitStatsProvider).value;
    final isCrisis = ref.watch(isCrisisDayProvider);
    final days = stats?.duration.inDays ?? 0;
    final streak = ref.watch(streakProvider);
    final isFocusMode = ref.watch(isFocusModeProvider);

    if (isFocusMode && widget.showLogo) {
      return const SizedBox.shrink(); 
    }

    ref.listen(milestonePulseProvider, (prev, next) {
      if (next) {
        _triggerPulse();
        ref.read(milestonePulseProvider.notifier).state = false;
      }
    });

    return Stack(
      children: [
        ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: AppBar(
              systemOverlayStyle: SystemUiOverlayStyle.light,
              backgroundColor: _getSkyThemeColor(),
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: widget.centerTitle,
              leading: (canPop || currentIndex != 0)
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        if (canPop) {
                          Navigator.of(context).pop();
                        } else {
                          ref.read(navigationIndexProvider.notifier).state = 0;
                        }
                      },
                    )
                  : null,
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.showLogo) ...[
                    GestureDetector(
                      onDoubleTap: _playVoiceMotivation,
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(_scrollOffset * 0.005)
                          ..translate(0.0, 0.0, _scrollOffset * 0.1),
                        alignment: Alignment.center,
                        child: AnimatedBuilder(
                        animation: Listenable.merge([_logoController, _pulseController]),
                        builder: (context, child) {
                          return Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1 + (_logoController.value * 0.1)),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amberAccent.withOpacity(
                                    (0.2 * _logoController.value) + (_pulseController.value * 0.5)
                                  ),
                                  blurRadius: 10 * _glowAnimation.value,
                                  spreadRadius: 2 * _glowAnimation.value,
                                ),
                              ],
                            ),
                            child: Transform.scale(
                              scale: _glowAnimation.value,
                              child: const Icon(
                                Icons.air_rounded, // Fresh air / Freedom icon
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          );
                        },
                      ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Column(
                    crossAxisAlignment: widget.centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: _getTitleGradient(days),
                              ).createShader(bounds),
                              child: Text(
                                widget.title,
                                overflow: TextOverflow.ellipsis,
                                style: widget.titleStyle ??
                                    GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 19,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                            ),
                          ),
                          if (widget.showLogo) ...[
                            const SizedBox(width: 8),
                            if (days >= 7) _buildAchievementBadge(days)!,
                            if (days < 7) _buildLiveCounter(),
                            if (streak >= 3) ...[
                              const SizedBox(width: 8),
                              _buildStreakBadge(streak),
                            ],
                          ],
                        ],
                      ),
                      if (_getSmartSubtitle(stats, isCrisis).isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isCrisis ? Colors.orangeAccent.withOpacity(0.15) : Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isCrisis ? Colors.orangeAccent.withOpacity(0.3) : Colors.white10,
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            _getSmartSubtitle(stats, isCrisis),
                            style: widget.subtitleStyle ?? GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              color: isCrisis ? Colors.orangeAccent : Colors.white70,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              actions: [
                if (widget.actions != null) ...widget.actions!,
                if (!canPop)
                  IconButton(
                    icon: const Icon(Icons.short_text_rounded, size: 32, color: Colors.white),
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
    );
  }
}
