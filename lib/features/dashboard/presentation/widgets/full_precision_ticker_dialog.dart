import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/ticker_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

class FullPrecisionTickerDialog extends ConsumerWidget {
  final DateTime startDate;

  const FullPrecisionTickerDialog({super.key, required this.startDate});

  static void show(BuildContext context, DateTime startDate) {
    HapticFeedback.lightImpact();
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Kapat',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return FullPrecisionTickerDialog(startDate: startDate);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(precisionTickerNotifierProvider(startDate));
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final isLight = dayCycleTheme.isLightPhase;
    
    final Color cardBgColor = dayCycleTheme.glassCardColor;
    final Color cardBorderColor = dayCycleTheme.glassBorderColor;
    final Color textColor = isLight ? dayCycleTheme.textPrimary : Colors.white;
    final Color accentColor = isLight ? dayCycleTheme.displayAccent : dayCycleTheme.accentColor;

    final now = DateTime.now();
    final l10n = AppLocalizations.of(context)!;

    int years = 0;
    int months = 0;
    int weeks = 0;
    int days = 0;
    int h = 0;
    int m = 0;
    int s = 0;

    if (now.isAfter(startDate)) {
      final Duration duration = now.difference(startDate);
      final int totalDays = duration.inDays;
      years = totalDays ~/ 365;
      int rem = totalDays % 365;
      months = rem ~/ 30;
      rem = rem % 30;
      weeks = rem ~/ 7;
      days = rem % 7;

      h = duration.inHours % 24;
      m = duration.inMinutes % 60;
      s = duration.inSeconds % 60;
    }

    final topRowText = <String>[];
    if (years > 0) topRowText.add("$years ${l10n.years.toUpperCase()}");
    if (months > 0 || years > 0) topRowText.add("$months ${l10n.months.toUpperCase()}");
    if (weeks > 0 || months > 0 || years > 0) topRowText.add("$weeks ${l10n.weeks.toUpperCase()}");
    topRowText.add("$days ${l10n.days.toUpperCase()}");

    final topText = topRowText.join(" • ");
    final bottomText = "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                decoration: BoxDecoration(
                  color: cardBgColor.withValues(alpha: isLight ? 0.8 : 0.4),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: cardBorderColor.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.15),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      color: accentColor,
                      size: 40,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      topText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textColor.withValues(alpha: 0.9),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 1,
                      width: 100,
                      color: cardBorderColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      bottomText,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "SAAT : DAKİKA : SANİYE",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: textColor.withValues(alpha: 0.5),
                        letterSpacing: 2,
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
  }
}
