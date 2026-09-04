import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../providers/breathing_provider.dart';
import '../providers/stats_provider.dart';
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

/// 4. Hayal Sandığı (Dream Chest) Önizleme Kartı
class DreamChestPreviewCard extends ConsumerWidget {
  const DreamChestPreviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    const String goalName = "Kablosuz Kulaklık";
    const double goalCost = 1500.0;
    final double progress = (moneySaved / goalCost).clamp(0.0, 1.0);

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color amberColor = Colors.amberAccent;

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
                  color: amberColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.inventory_2_rounded, color: amberColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "HAYAL SANDIĞI HEDEFİ",
                      style: GoogleFonts.plusJakartaSans(
                        color: amberColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      goalName,
                      style: GoogleFonts.plusJakartaSans(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(amberColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "%${(progress * 100).toInt()}",
                    style: GoogleFonts.plusJakartaSans(
                      color: amberColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    formatTurkishCurrency(goalCost),
                    style: GoogleFonts.plusJakartaSans(
                      color: textColor.withOpacity(0.6),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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

/// 6. Günlük İrade & Mod Takibi Kartı
class WillpowerTrackerCard extends ConsumerStatefulWidget {
  const WillpowerTrackerCard({super.key});

  @override
  ConsumerState<WillpowerTrackerCard> createState() => _WillpowerTrackerCardState();
}

class _WillpowerTrackerCardState extends ConsumerState<WillpowerTrackerCard> {
  int _selectedMood = 1;

  static const List<Map<String, dynamic>> _moods = [
    {"label": "Güçlü", "icon": Icons.sentiment_very_satisfied_rounded, "color": Color(0xFF69F0AE)},
    {"label": "Kararlı", "icon": Icons.sentiment_satisfied_rounded, "color": Color(0xFF00E5FF)},
    {"label": "Zor", "icon": Icons.sentiment_neutral_rounded, "color": Colors.orangeAccent},
    {"label": "Zayıf", "icon": Icons.sentiment_very_dissatisfied_rounded, "color": Color(0xFFFF5252)},
  ];

  @override
  Widget build(BuildContext context) {
    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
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
              Text(
                "GÜNLÜK İRADE DURUMUN",
                style: GoogleFonts.plusJakartaSans(
                  color: textColor.withOpacity(0.7),
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(_moods.length, (index) {
                  final mood = _moods[index];
                  final bool isSelected = index == _selectedMood;
                  final Color moodColor = mood["color"] as Color;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _moods.length - 1 ? 6.0 : 0.0,
                      ),
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedMood = index);
                          if (mood["label"] == "Zayıf") {
                            ref.read(breathingProvider.notifier).startExercise();
                          }
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? moodColor.withOpacity(0.25)
                                : (isLight ? Colors.black.withOpacity(0.06) : Colors.white10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? moodColor : Colors.transparent,
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  mood["icon"] as IconData,
                                  color: isSelected ? moodColor : textColor.withOpacity(0.54),
                                  size: 16,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  mood["label"] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: isSelected ? textColor : textColor.withOpacity(0.54),
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
