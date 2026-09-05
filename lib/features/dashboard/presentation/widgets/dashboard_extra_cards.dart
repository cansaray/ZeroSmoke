import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../providers/breathing_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_streak_provider.dart';
import 'pulsing_flame_streak_chip.dart';
import '../../models/health_milestone.dart';

String formatTurkishCurrency(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final integerPart = parts[0].replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
  return "$integerPart,${parts[1]} ₺";
}

String formatTurkishNumber(int number) {
  return number.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
}

/// 1. Kazanılan Tasarruf Kartı
class FinancialSavingsCard extends ConsumerWidget {
  const FinancialSavingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color profitColor = Color(0xFF10B981);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.18),
              width: 0.8,
            ),
            gradient: LinearGradient(
              colors: [
                profitColor.withOpacity(0.15),
                profitColor.withOpacity(0.03),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: profitColor.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.account_balance_wallet_rounded, color: profitColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "KAZANILAN TASARRUF",
                      style: GoogleFonts.plusJakartaSans(
                        color: profitColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatTurkishCurrency(moneySaved),
                      style: GoogleFonts.plusJakartaSans(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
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
}

/// 2. İçilmeyen Sigara / Dal Kartı
class CigarettesNotSmokedCard extends ConsumerWidget {
  const CigarettesNotSmokedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final int cigarettesNotSmoked = stats?.notSmokedCount ?? 0;

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color cyanColor = Color(0xFF00E5FF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.18),
              width: 0.8,
            ),
            gradient: LinearGradient(
              colors: [
                cyanColor.withOpacity(0.15),
                cyanColor.withOpacity(0.03),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cyanColor.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.smoke_free_rounded, color: cyanColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "İÇİLMEYEN SİGARA",
                      style: GoogleFonts.plusJakartaSans(
                        color: cyanColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${formatTurkishNumber(cigarettesNotSmoked)} Dal",
                      style: GoogleFonts.plusJakartaSans(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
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
}

/// 3. Yaklaşan Sağlık Hedefi İlerleme Kartı
class NextMilestoneCard extends ConsumerWidget {
  const NextMilestoneCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final allMilestones = milestones;

    HealthMilestone? nextMilestone;
    double progress = 1.0;

    if (stats != null) {
      for (final m in allMilestones) {
        if (stats.duration < m.duration) {
          nextMilestone = m;
          progress = (stats.duration.inSeconds / m.duration.inSeconds).clamp(0.0, 1.0);
          break;
        }
      }
    }

    if (nextMilestone == null) {
      nextMilestone = allMilestones.last;
      progress = 1.0;
    }

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color activeColor = Color(0xFF00E5FF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.18),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(nextMilestone.icon, color: activeColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "YAKLAŞAN BİYOLOJİK HEDEF",
                          style: GoogleFonts.plusJakartaSans(
                            color: activeColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nextMilestone.title,
                          style: GoogleFonts.plusJakartaSans(
                            color: textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    "%${(progress * 100).toInt()}",
                    style: GoogleFonts.plusJakartaSans(
                      color: activeColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(activeColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 4. Hayal Sandığı (Dream Chest) Wallpaper-Embedded Frameless Widget
class DreamChestPreviewCard extends ConsumerWidget {
  const DreamChestPreviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    const String goalName = "Kablosuz Kulaklık";
    const double goalCost = 1500.0;
    final double progress = (moneySaved / goalCost).clamp(0.0, 1.0);
    const Color amberColor = Colors.amberAccent;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.inventory_2_rounded,
                color: amberColor,
                size: 18,
                shadows: <Shadow>[
                  Shadow(color: Colors.black87, blurRadius: 8),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "HAYAL SANDIĞI • $goalName",
                  style: GoogleFonts.plusJakartaSans(
                    color: amberColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    shadows: const <Shadow>[
                      Shadow(blurRadius: 8),
                    ],
                  ),
                ),
              ),
              Text(
                "%${(progress * 100).toInt()}",
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  shadows: const <Shadow>[
                    Shadow(blurRadius: 8),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(amberColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// 5. Hızlı Rahatlama & Nefes Egzersizi Kısayolu Kartı
class QuickReliefCard extends ConsumerWidget {
  const QuickReliefCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color reliefColor = Color(0xFF69F0AE);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.18),
              width: 0.8,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: reliefColor.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.air_rounded, color: reliefColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "İSTEK BASTIRMA",
                      style: GoogleFonts.plusJakartaSans(
                        color: reliefColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "1 Dakikalık Derin Nefes",
                      style: GoogleFonts.plusJakartaSans(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  ref.read(breathingProvider.notifier).startExercise();
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 18, color: Colors.black),
                label: Text(
                  "Başlat",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: reliefColor,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 6. Günlük İrade & Mod Takibi Frameless Pure Emoji & Text Status Widget
class WillpowerTrackerCard extends ConsumerStatefulWidget {
  const WillpowerTrackerCard({super.key});

  @override
  ConsumerState<WillpowerTrackerCard> createState() => _WillpowerTrackerCardState();
}

class _WillpowerTrackerCardState extends ConsumerState<WillpowerTrackerCard>
    with SingleTickerProviderStateMixin {
  int _selectedMood = 0;
  int? _animatingIndex;
  late final ConfettiController _confettiController;
  DateTime _lastTapTime = DateTime.fromMillisecondsSinceEpoch(0);
  List<Color> _particleColors = const <Color>[Color(0xFF69F0AE)];
  Alignment _confettiAlignment = const Alignment(-0.75, -0.2);

  static const List<Map<String, dynamic>> _moods = <Map<String, dynamic>>[
    {"label": "Güçlü", "emoji": "😎", "color": Color(0xFF69F0AE), "level": 4},
    {"label": "Kararlı", "emoji": "😤", "color": Color(0xFF00E5FF), "level": 3},
    {"label": "Zor", "emoji": "😓", "color": Colors.orangeAccent, "level": 2},
    {"label": "Zayıf", "emoji": "🥺", "color": Color(0xFFFF5252), "level": 1},
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(milliseconds: 600));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _handleMoodTap(int index) {
    final DateTime now = DateTime.now();
    if (now.difference(_lastTapTime).inMilliseconds < 300) return;
    _lastTapTime = now;

    final mood = _moods[index];
    final String label = mood["label"] as String;
    final String emoji = mood["emoji"] as String;
    final int level = mood["level"] as int;

    // Differentiated Haptic Emotion Scale Calibration
    if (label == "Güçlü") {
      HapticFeedback.heavyImpact();
    } else if (label == "Kararlı") {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }

    setState(() {
      _selectedMood = index;
      _animatingIndex = index;

      // Selective particle colors & burst alignment matching tapped emoji position
      if (label == "Güçlü") {
        _particleColors = const <Color>[Color(0xFF69F0AE)];
        _confettiAlignment = const Alignment(-0.75, -0.2);
      } else if (label == "Kararlı") {
        _particleColors = const <Color>[Color(0xFF00E5FF)];
        _confettiAlignment = const Alignment(-0.25, -0.2);
      }
    });

    // Record mood in Willpower Streak Engine
    ref.read(willpowerStreakProvider.notifier).recordMood(label, emoji, level);

    if (label == "Güçlü" || label == "Kararlı") {
      _confettiController.stop();
      _confettiController.play();
    } else if (label == "Zayıf") {
      ref.read(breathingProvider.notifier).startExercise();
    }

    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() => _animatingIndex = null);
      }
    });
  }

  Widget _buildWillpowerStreakChip(WillpowerStreakData streakData) {
    return PulsingFlameStreakChip(streakData: streakData);
  }

  @override
  Widget build(BuildContext context) {
    final Color activeMoodColor = _moods[_selectedMood]["color"] as Color;
    final WillpowerStreakData streakData = ref.watch(willpowerStreakProvider);

    return Stack(
      alignment: Alignment.topCenter,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Dynamic Mood Selection Text Glow Shift (duration: 300ms, curve: Curves.easeInOut)
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  begin: activeMoodColor,
                  end: activeMoodColor,
                ),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                builder: (BuildContext context, Color? animatedColor, Widget? child) {
                  final Color glowColor = animatedColor ?? const Color(0xFF69F0AE);
                  return Text(
                    "Bugün nasıl hissediyorsun kendini?",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.5,
                      shadows: <Shadow>[
                        Shadow(
                          color: glowColor.withValues(alpha: 0.85),
                          blurRadius: 12,
                        ),
                        Shadow(
                          color: glowColor.withValues(alpha: 0.40),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(_moods.length, (int index) {
                  final mood = _moods[index];
                  final bool isSelected = index == _selectedMood;
                  final bool isBouncing = index == _animatingIndex;
                  final Color moodColor = mood["color"] as Color;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _moods.length - 1 ? 4.0 : 0.0,
                      ),
                      child: InkWell(
                        onTap: () => _handleMoodTap(index),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedScale(
                          scale: isBouncing ? 1.25 : 1.0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.elasticOut,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    mood["emoji"] as String,
                                    style: TextStyle(
                                      fontSize: isSelected ? 20 : 16,
                                      shadows: const <Shadow>[
                                        Shadow(blurRadius: 8),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    mood["label"] as String,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                                      color: isSelected ? moodColor : Colors.white60,
                                      shadows: const <Shadow>[
                                        Shadow(blurRadius: 8),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              if (streakData.streakDays >= 2) ...<Widget>[
                const SizedBox(height: 12),
                _buildWillpowerStreakChip(streakData),
              ],
            ],
          ),
        ),
        Align(
          alignment: _confettiAlignment,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            colors: _particleColors,
            numberOfParticles: 16,
            gravity: 0.3,
          ),
        ),
      ],
    );
  }
}

