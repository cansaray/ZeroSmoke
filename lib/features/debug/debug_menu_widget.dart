import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/preferences_service.dart';
import '../achievements/domain/models/achievement_model.dart';
import '../achievements/presentation/providers/medal_ceremony_provider.dart';
import '../onboarding/presentation/screens/onboarding_screen.dart';

final StateProvider<int> debugForceSloganProvider =
    StateProvider<int>((StateProviderRef<int> ref) => 0);

class DebugMenuWidget extends ConsumerWidget {
  const DebugMenuWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.05),
        border: Border.all(color: Colors.red, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.bug_report, color: Colors.red),
              const SizedBox(width: 8),
              Text(
                "DEV MODE",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.withValues(alpha: 0.2)),
            onPressed: () async {
              final PreferencesService prefsService =
                  ref.read(preferencesServiceProvider);
              await prefsService.setBool('is_first_launch', true);
              if (context.mounted) {
                Navigator.of(context, rootNavigator: true).pushReplacement(
                  MaterialPageRoute<void>(
                      builder: (_) => const OnboardingScreen()),
                );
              }
            },
            child: const Text("Test İlk Kurulum (Onboarding)"),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.withValues(alpha: 0.2)),
            onPressed: () {
              Navigator.pop(context); // Close the drawer
              final Achievement dummyMedal = allAchievements.firstWhere(
                  (Achievement a) => a.requiredDays >= 7,
                  orElse: () => allAchievements.first);
              ref
                  .read(medalCeremonyNotifierProvider.notifier)
                  .debugTriggerCeremony(dummyMedal);
            },
            child: const Text("Test Madalya Sistemi"),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.withValues(alpha: 0.2)),
            onPressed: () {
              Navigator.pop(context); // Close the drawer
              ref.read(debugForceSloganProvider.notifier).state =
                  DateTime.now().millisecondsSinceEpoch;
            },
            child: const Text("Test Slogan & Renk (Neon)"),
          ),
        ],
      ),
    );
  }
}
