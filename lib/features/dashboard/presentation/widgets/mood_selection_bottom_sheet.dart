import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/mood_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/willpower_streak_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';

/// Shows Glassmorphic Mood Selector Dialog
Future<void> showGlassmorphicMoodBottomSheet({
  required BuildContext context,
  required WidgetRef ref,
  required VoidCallback onMoodLogged,
}) async {
  HapticFeedback.mediumImpact();
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: "MoodSelector",
    barrierColor: Colors.black.withOpacity(0.65),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
    transitionBuilder: (context, anim1, anim2, child) {
      final CurvedAnimation curvedAnimation = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOutBack,
      );
      return ScaleTransition(
        scale: curvedAnimation,
        child: Align(
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115).withOpacity(0.92),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withOpacity(0.12),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purpleAccent.withOpacity(0.20),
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
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)?.dashboardSelectMood ?? "RUH HALİNİ SEÇ",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white54, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...kMoodOptions.map((mood) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(selectedMoodProvider.notifier).state =
                                  mood;
                              ref
                                  .read(willpowerStreakProvider.notifier)
                                  .recordMood(
                                      mood.label, mood.emoji, mood.level);
                              NotificationService
                                  .suppressUpcomingMoodReminderForSlot(
                                      DateTime.now());
                              onMoodLogged();
                              Navigator.pop(context);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: mood.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: mood.color.withOpacity(0.40),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    mood.emoji,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  Text(
                                    mood.getLocalizedLabel(ref.read(localeProvider).languageCode),
                                    style: TextStyle(
                                      color: mood.color,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: mood.color.withOpacity(0.7),
                                    size: 14,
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
      );
    },
  );
}
