import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';

class DynamicGreetingWidget extends ConsumerWidget {
  const DynamicGreetingWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    
    final user = ref.watch(currentUserProvider);
    final String? rawName = user?.displayName;
    final String userName = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName.trim().split(' ').first
        : "";

    final now = DateTime.now();
    final int currentHour = now.hour;

    String greetingMessage;

    if (userName.isEmpty) {
      greetingMessage = l10n.greetingWelcome;
    } else {
      if (currentHour >= 5 && currentHour < 12) {
        greetingMessage = l10n.greetingMorning(userName);
      } else if (currentHour >= 12 && currentHour < 18) {
        greetingMessage = l10n.greetingAfternoon(userName);
      } else if (currentHour >= 18 && currentHour < 23) {
        greetingMessage = l10n.greetingEvening(userName);
      } else {
        greetingMessage = l10n.greetingNight(userName);
      }
    }

    final Color textColor = dayCycleTheme.isLightPhase 
        ? const Color(0xFF334155) 
        : Colors.white70; // dark slate in day, light gray at night

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: Text(
        greetingMessage,
        key: ValueKey(greetingMessage),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}
