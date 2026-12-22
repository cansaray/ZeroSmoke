import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/mood_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/willpower_streak_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

import '../../../../core/localization/locale_provider.dart';

/// Shows Glassmorphic Mood Selector Dialog with clean vector icon badges.
Future<void> showGlassmorphicMoodBottomSheet({
  required BuildContext context,
  required WidgetRef ref,
  required VoidCallback onMoodLogged,
}) async {
  HapticFeedback.mediumImpact();
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'MoodSelector',
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (BuildContext context, Animation<double> anim1, Animation<double> anim2) =>
        const SizedBox.shrink(),
    transitionBuilder: (BuildContext context, Animation<double> anim1, Animation<double> anim2, Widget child) {
      final CurvedAnimation curvedAnimation = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOutCubic,
      );
      final String langCode = ref.read(localeProvider).languageCode;

      return ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1.0).animate(curvedAnimation),
        child: FadeTransition(
          opacity: curvedAnimation,
          child: Align(
            alignment: Alignment.center,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.86,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1115).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1.2,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              AppLocalizations.of(context)?.dashboardSelectMood ?? 'RUH HALİNİ SEÇ',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...kMoodOptions.map((MoodOption mood) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                ref.read(selectedMoodProvider.notifier).state = mood;
                                ref
                                    .read(willpowerStreakProvider.notifier)
                                    .recordMood(mood.label, mood.emoji, mood.level);
                                NotificationService.suppressUpcomingMoodReminderForSlot(DateTime.now());
                                onMoodLogged();
                                Navigator.pop(context);
                              },
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: mood.color.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: mood.color.withValues(alpha: 0.35),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: mood.color.withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: mood.color.withValues(alpha: 0.4)),
                                      ),
                                      child: Icon(mood.icon, color: mood.color, size: 22),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            mood.getLocalizedLabel(langCode),
                                            style: GoogleFonts.plusJakartaSans(
                                              color: mood.color,
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            mood.getLocalizedSubtext(langCode),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              color: Colors.white60,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: mood.color.withValues(alpha: 0.65),
                                      size: 13,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
