import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/services/audio_service.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';

/// Allows previewing the 10-second dial countdown & word-by-word 2027 celebration
/// from the hidden Developer Gift panel without consuming the real Dec 31 one-shot flag.
final StateProvider<bool> previewMidnight2027Provider = StateProvider<bool>((Ref ref) => false);

/// Replaces the center dial contents during the final 10 seconds before 2027 (10..1).
class DialTenSecondCountdown extends StatelessWidget {
  final int secondsLeft;

  const DialTenSecondCountdown({
    super.key,
    required this.secondsLeft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      child: Container(
        width: 230,
        height: 230,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              NewYear2027Service.champagneGold.withValues(alpha: 0.24),
              NewYear2027Service.midnightBgBottom.withValues(alpha: 0.92),
              NewYear2027Service.midnightBgTop,
            ],
          ),
          border: Border.all(
            color: NewYear2027Service.champagneGold,
            width: 2.2,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: NewYear2027Service.champagneGold.withValues(alpha: 0.45),
              blurRadius: 36,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              '2027\'YE SON',
              style: GoogleFonts.cinzel(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: NewYear2027Service.champagneGold,
                letterSpacing: 2.2,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.55, end: 1.0).animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                    ),
                    child: child,
                  ),
                );
              },
              child: Text(
                '$secondsLeft',
                key: ValueKey<int>(secondsLeft),
                style: GoogleFonts.rajdhani(
                  fontSize: 96,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.0,
                  shadows: <Shadow>[
                    Shadow(
                      color: NewYear2027Service.champagneGold.withValues(alpha: 0.85),
                      blurRadius: 28,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen one-time-only midnight 2027 celebration overlay.
/// Hides all dashboard UI, bursts golden confetti, plays celebration fanfare,
/// and animates huge glowing words one by one:
/// HOŞ GELDİN → 2027 → MUTLU → SAĞLIKLI → DUMANSIZ → YILLAR ✨
class NewYearMidnightCelebrationOverlay extends ConsumerStatefulWidget {
  final VoidCallback onFinished;

  const NewYearMidnightCelebrationOverlay({
    super.key,
    required this.onFinished,
  });

  @override
  ConsumerState<NewYearMidnightCelebrationOverlay> createState() =>
      _NewYearMidnightCelebrationOverlayState();
}

class _NewYearMidnightCelebrationOverlayState
    extends ConsumerState<NewYearMidnightCelebrationOverlay> {
  static const List<({String word, Duration hold, bool isHeroYear})> _sequence =
      <({String word, Duration hold, bool isHeroYear})>[
    (word: 'HOŞ GELDİN', hold: Duration(milliseconds: 1650), isHeroYear: false),
    (word: '2027', hold: Duration(milliseconds: 2100), isHeroYear: true),
    (word: 'MUTLU', hold: Duration(milliseconds: 1350), isHeroYear: false),
    (word: 'SAĞLIKLI', hold: Duration(milliseconds: 1450), isHeroYear: false),
    (word: 'DUMANSIZ', hold: Duration(milliseconds: 1550), isHeroYear: false),
    (word: 'YILLAR ✨', hold: Duration(milliseconds: 2400), isHeroYear: false),
  ];

  late final ConfettiController _topConfetti;
  late final ConfettiController _bottomConfetti;
  int _wordIndex = 0;

  @override
  void initState() {
    super.initState();
    _topConfetti = ConfettiController(duration: const Duration(seconds: 9))..play();
    _bottomConfetti = ConfettiController(duration: const Duration(seconds: 9))..play();
    unawaited(_runSequence());
  }

  Future<void> _runSequence() async {
    HapticFeedback.heavyImpact();
    unawaited(ref.read(audioServiceProvider).playCelebrationApplause());

    for (int i = 0; i < _sequence.length; i++) {
      if (!mounted) return;
      setState(() => _wordIndex = i);
      HapticFeedback.mediumImpact();
      await Future<void>.delayed(_sequence[i].hold);
    }

    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _topConfetti.dispose();
    _bottomConfetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ({String word, Duration hold, bool isHeroYear}) current = _sequence[_wordIndex];

    return Positioned.fill(
      child: Material(
        color: NewYear2027Service.midnightBgTop,
        child: Stack(
          children: <Widget>[
            // Deep Midnight Gold Radial Glow
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.05,
                  colors: <Color>[
                    Color(0xFF231F14),
                    NewYear2027Service.midnightBgBottom,
                    NewYear2027Service.midnightBgTop,
                  ],
                ),
              ),
            ),

            // Top Confetti Cannon
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _topConfetti,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.08,
                numberOfParticles: 26,
                gravity: 0.16,
                colors: const <Color>[
                  NewYear2027Service.champagneGold,
                  NewYear2027Service.warmGold,
                  NewYear2027Service.emeraldWin,
                  Colors.white,
                ],
              ),
            ),

            // Center Confetti Burst
            Align(
              alignment: Alignment.center,
              child: ConfettiWidget(
                confettiController: _bottomConfetti,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.04,
                numberOfParticles: 18,
                gravity: 0.12,
                colors: const <Color>[
                  NewYear2027Service.champagneGold,
                  Colors.white,
                  Color(0xFFBAE6FD),
                ],
              ),
            ),

            // Huge Glowing Word-by-Word Typography
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.72, end: 1.0).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: FittedBox(
                    key: ValueKey<int>(_wordIndex),
                    fit: BoxFit.scaleDown,
                    child: Text(
                      current.word,
                      textAlign: TextAlign.center,
                      style: current.isHeroYear
                          ? GoogleFonts.rajdhani(
                              fontSize: 108,
                              fontWeight: FontWeight.w900,
                              color: NewYear2027Service.champagneGold,
                              letterSpacing: 6,
                              shadows: <Shadow>[
                                Shadow(
                                  color: NewYear2027Service.champagneGold.withValues(alpha: 0.85),
                                  blurRadius: 36,
                                ),
                              ],
                            )
                          : GoogleFonts.cinzel(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 3.5,
                              shadows: <Shadow>[
                                Shadow(
                                  color: NewYear2027Service.champagneGold.withValues(alpha: 0.75),
                                  blurRadius: 28,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
