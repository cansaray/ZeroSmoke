import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/features/dashboard/domain/motivation_service.dart';
import '../providers/breathing_provider.dart';
import '../providers/water_intake_provider.dart';

/// Priorities for the Smart Coaching Panel
enum SmartCoachingPriority {
  hydration, // Priority 1: Water Deficiency
  morning, // Priority 2: Morning Startup
  night, // Priority 3: Recovery Mode (Night)
  manifesto, // Priority 4: Default / Manifesto of the Day
}

/// Matrix Provider evaluating current state and returning the top priority
final smartCoachingPriorityProvider = Provider<SmartCoachingPriority>((ref) {
  final waterAmount = ref.watch(waterIntakeProvider);
  final lastIntakeTime = ref.watch(lastWaterIntakeTimeProvider);
  final now = DateTime.now();
  final hour = now.hour;

  // Priority 1 (Water Deficiency):
  // If 4 hours have passed since the last water intake, or if it is midday (12:00-17:59) and the water goal is below 30% (< 0.75 L)
  final bool isMidday = hour >= 12 && hour < 18;
  final bool isGoalBelow30Percent = waterAmount < 0.75;

  bool isFourHoursSinceLastIntake = false;
  if (lastIntakeTime != null) {
    isFourHoursSinceLastIntake = now.difference(lastIntakeTime).inHours >= 4;
  } else {
    // If no water has been logged yet today and current hour is 10:00 or later (4+ hours into morning)
    if (hour >= 10) {
      isFourHoursSinceLastIntake = true;
    }
  }

  if (isFourHoursSinceLastIntake || (isMidday && isGoalBelow30Percent)) {
    return SmartCoachingPriority.hydration;
  }

  // Priority 2 (Morning Startup):
  // First launch between 06:00 and 09:00
  if (hour >= 6 && hour < 9) {
    return SmartCoachingPriority.morning;
  }

  // Priority 3 (Night):
  // Between 23:00 and 05:00
  if (hour >= 23 || hour < 5) {
    return SmartCoachingPriority.night;
  }

  // Priority 4 (Default):
  return SmartCoachingPriority.manifesto;
});

/// Smart Coaching Panel (SmartFocusBanner)
/// Replaces the static manifesto card on the main dashboard screen with a dynamic priority-driven card.
class SmartFocusBanner extends ConsumerStatefulWidget {
  const SmartFocusBanner({super.key});

  @override
  ConsumerState<SmartFocusBanner> createState() => _SmartFocusBannerState();
}

class _SmartFocusBannerState extends ConsumerState<SmartFocusBanner>
    with SingleTickerProviderStateMixin {
  late List<MotivationItem> _quotes;
  int _quoteIndex = 0;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _quotes = MotivationService.getAllItems();
    if (_quotes.isNotEmpty) {
      _quoteIndex = Random().nextInt(_quotes.length);
    }
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _cycleQuote() {
    HapticFeedback.lightImpact();
    _animController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _quoteIndex = (_quoteIndex + 1) % _quotes.length;
      });
      _animController.forward();
    });
  }

  String _getUserFirstName() {
    final user = ref.watch(currentUserProvider);
    final String? rawName = user?.displayName;
    if (rawName != null && rawName.trim().isNotEmpty) {
      return rawName.trim().split(' ').first;
    }
    return "Kadir";
  }

  @override
  Widget build(BuildContext context) {
    final priority = ref.watch(smartCoachingPriorityProvider);
    final dayCycleTheme =
        DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    final Color cardBgColor = dayCycleTheme.glassCardColor;
    final Color borderColor = dayCycleTheme.glassBorderColor;
    final Color bodyTextColor = dayCycleTheme.textPrimary;

    // Define visual attributes based on priority
    late final Color leftStripColor;
    late final String headerLabel;
    late final String bodyText;
    late final VoidCallback onTapAction;
    VoidCallback? onLongPressAction;

    switch (priority) {
      case SmartCoachingPriority.hydration:
        leftStripColor = const Color(0xFF2196F3); // Vibrant Blue
        headerLabel = "💧 HYDRATION ALERT";
        final name = _getUserFirstName();
        bodyText = "$name, hydration is essential for recovery. Drink water now.";
        onTapAction = () {
          ref.read(waterIntakeProvider.notifier).addWater(0.25);
          HapticFeedback.mediumImpact();
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "+250 ml su eklendi! 💧",
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
              backgroundColor: const Color(0xFF1E293B),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        };
        break;

      case SmartCoachingPriority.morning:
        leftStripColor = const Color(0xFFFF9800); // Vibrant Orange
        headerLabel = "🌅 MORNING ROUTINE";
        bodyText = "Time to fire up your metabolism. Start the day with focus.";
        onTapAction = () {
          HapticFeedback.mediumImpact();
          ref.read(breathingProvider.notifier).startExercise();
        };
        break;

      case SmartCoachingPriority.night:
        leftStripColor = const Color(0xFF5E35B1); // Purple / Navy
        headerLabel = "🌙 RECOVERY MODE";
        bodyText = "Your lungs are regenerating. Focus on sleep.";
        onTapAction = () {
          HapticFeedback.lightImpact();
        };
        break;

      case SmartCoachingPriority.manifesto:
        leftStripColor = dayCycleTheme.accentColor;
        headerLabel = "";
        if (_quotes.isNotEmpty) {
          bodyText = _quotes[_quoteIndex].content.replaceAll('**', '').trim();
        } else {
          bodyText = "Her yeni gün, daha temiz ve güçlü bir akciğer için yeni bir şanstır.";
        }
        onTapAction = _cycleQuote;
        onLongPressAction = () {
          HapticFeedback.mediumImpact();
          Clipboard.setData(ClipboardData(text: bodyText));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Motivasyon sözü panoya kopyalandı!"),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        };
        break;
    }

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTapAction,
                onLongPress: onLongPressAction,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: cardBgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Sol Dikey Aksan Çizgisi (Left strip)
                        Container(
                          width: 5,
                          decoration: BoxDecoration(
                            color: leftStripColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                        ),
                        // Main Content Area with Generous Internal Padding (18 dp)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: FadeTransition(
                              opacity: _animController,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (headerLabel.isNotEmpty) ...[
                                    Row(
                                      children: [
                                        Text(
                                          headerLabel,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: leftStripColor,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                        const Spacer(),
                                        if (priority == SmartCoachingPriority.hydration)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: leftStripColor.withOpacity(0.15),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.add_rounded,
                                                  size: 12,
                                                  color: leftStripColor,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  "+250 ml",
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: leftStripColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        else if (priority == SmartCoachingPriority.morning)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: leftStripColor.withOpacity(0.15),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.play_arrow_rounded,
                                                  size: 12,
                                                  color: leftStripColor,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  "Nefes Egzersizi",
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: leftStripColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  // Body Text: 16 sp, w600, theme.textPrimary
                                  Text(
                                    bodyText,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: bodyTextColor,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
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
}
