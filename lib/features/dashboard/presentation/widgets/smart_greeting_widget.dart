import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';

class SmartGreetingWidget extends ConsumerWidget {
  const SmartGreetingWidget({super.key});

  int _parseHour(String timeString) {
    if (timeString.contains("Sabah") || timeString.contains("Morning")) return 9;
    if (timeString.contains("Öğle") || timeString.contains("Meal")) return 13;
    if (timeString.contains("İş") || timeString.contains("Work")) return 15;
    if (timeString.contains("Gece") || timeString.contains("Night")) return 22;
    return 15; // default fallback
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    
    final user = ref.watch(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!.split(' ').first
        : "Dostum";

    final userStatsAsync = ref.watch(userStatsNotifierProvider);
    final userStats = userStatsAsync.value;

    final now = DateTime.now();
    final int currentHour = now.hour;
    final int currentMinute = now.minute;
    final int currentTimeInMinutes = currentHour * 60 + currentMinute;

    String greetingMessage = "";
    bool isAlert = false;
    VoidCallback? onTapAction;

    // Logic:
    // Priority 1: Crisis approaching
    bool isCrisisApproaching = false;
    if (userStats != null && userStats.criticalCrisisHour != null) {
      final crisisHourStr = userStats.criticalCrisisHour!;
      final int crisisH = _parseHour(crisisHourStr);
      final int crisisTimeInMinutes = crisisH * 60;
      
      final int diff = crisisTimeInMinutes - currentTimeInMinutes;
      if (diff > 0 && diff <= 15) {
        isCrisisApproaching = true;
      }
    }

    if (isCrisisApproaching) {
      greetingMessage = l10n.greetingCrisisApproaching(userName);
      isAlert = true;
      onTapAction = () {
        // Open Water counter or similar (not fully defined, placeholder for now)
      };
    } 
    // Priority 2: Midday water reminder
    else if (currentHour >= 12 && currentHour <= 14) {
      // Assuming we just randomly show water reminder or if a real water log exists we check it.
      // For now, we show it during midday.
      greetingMessage = l10n.greetingWaterReminder(userName);
      isAlert = true;
      onTapAction = () {
        // Placeholder for water counter
      };
    } 
    // Priority 3: Random motivation based on time
    else {
      final random = math.Random();
      if (currentHour >= 5 && currentHour < 12) {
        final options = [
          l10n.greetingMorning1(userName),
          l10n.greetingMorning2(userName),
          l10n.greetingMorning3(userName),
          l10n.greetingMorning4(userName),
        ];
        greetingMessage = options[random.nextInt(options.length)];
      } else if (currentHour >= 12 && currentHour < 18) {
        final options = [
          l10n.greetingNoon1(userName),
          l10n.greetingNoon2(userName),
          l10n.greetingNoon3(userName),
          l10n.greetingNoon4(userName),
        ];
        greetingMessage = options[random.nextInt(options.length)];
      } else if (currentHour >= 18 && currentHour < 22) {
        final options = [
          l10n.greetingEvening1(userName),
          l10n.greetingEvening2(userName),
          l10n.greetingEvening3(userName),
          l10n.greetingEvening4(userName),
        ];
        greetingMessage = options[random.nextInt(options.length)];
      } else {
        final options = [
          l10n.greetingNight1(userName),
          l10n.greetingNight2(userName),
          l10n.greetingNight3(userName),
          l10n.greetingNight4(userName),
        ];
        greetingMessage = options[random.nextInt(options.length)];
      }
    }

    final Color textColor = dayCycleTheme.isLightPhase 
        ? const Color(0xFF334155) 
        : Colors.white70; // deep slate gray in day, light gray at night

    return GestureDetector(
      onTap: onTapAction,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: Text(
          greetingMessage,
          key: ValueKey(greetingMessage),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: isAlert ? FontWeight.w600 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
