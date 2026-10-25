import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../navigation/navigation_provider.dart';
import '../theme/day_cycle_theme.dart';
import '../theme/day_cycle_controller.dart';
import '../../features/dashboard/presentation/screens/main_navigation_screen.dart';
import '../../features/dashboard/presentation/providers/focus_provider.dart';
import '../../features/dashboard/presentation/providers/stats_provider.dart';
import '../../features/dashboard/presentation/widgets/app_bar_greeting_banner.dart';

class CustomAppBar extends ConsumerStatefulWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool showLogo;
  final bool showMenuButton;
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
    this.showMenuButton = true,
    this.scrollController,
  });

  @override
  ConsumerState<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends ConsumerState<CustomAppBar> {
  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playVoiceMotivation() async {
    HapticFeedback.mediumImpact();
    await _audioPlayer.play(AssetSource('audio/success.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    final int currentIndex = ref.watch(navigationIndexProvider);
    final isFocusMode = ref.watch(isFocusModeProvider);

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    if (isFocusMode && widget.showLogo) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: AppBar(
                systemOverlayStyle: SystemUiOverlayStyle.light,
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                centerTitle: widget.centerTitle,
                leading: widget.leading ??
                    ((canPop || currentIndex != 0)
                        ? IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Color(0xFF8E9EB5)),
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
                title: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(greetingTriggerProvider.notifier).state++;
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.showLogo) ...[
                        GestureDetector(
                          onDoubleTap: _playVoiceMotivation,
                          child: const Icon(
                            Icons.air_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: widget.titleStyle ??
                                GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  if (widget.actions != null) ...widget.actions!,
                  if (!canPop && currentIndex == 0) ...[
                    Builder(
                      builder: (context) {
                        final stats = ref.watch(quitStatsProvider).value;
                        final int streakDays = stats?.duration.inDays ?? 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            "🔥 $streakDays Gün",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: dayCycleTheme.accentText,
                              letterSpacing: 0.3,
                              shadows: [
                                Shadow(
                                  color: dayCycleTheme.accentText.withValues(alpha: 0.45),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                  ],
                  if (!canPop && widget.showMenuButton)
                    IconButton(
                      icon: const Icon(Icons.menu_rounded, size: 28, color: Color(0xFF8E9EB5)),
                      onPressed: () {
                        showTopDownNavigationMenu(context, ref);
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
