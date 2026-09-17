import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/achievement_model.dart';

class MedalCeremonyState {
  final Achievement? ceremonyMedal;
  final bool isFlipped;
  final bool isChecked;

  const MedalCeremonyState({
    this.ceremonyMedal,
    this.isFlipped = false,
    this.isChecked = false,
  });

  MedalCeremonyState copyWith({
    Achievement? ceremonyMedal,
    bool? isFlipped,
    bool? isChecked,
    bool clearMedal = false,
  }) {
    return MedalCeremonyState(
      ceremonyMedal: clearMedal ? null : (ceremonyMedal ?? this.ceremonyMedal),
      isFlipped: isFlipped ?? this.isFlipped,
      isChecked: isChecked ?? this.isChecked,
    );
  }

  bool get isCeremonyActive => ceremonyMedal != null;
}

class MedalCeremonyNotifier extends StateNotifier<MedalCeremonyState> {
  MedalCeremonyNotifier() : super(const MedalCeremonyState());

  static const String _keyCelebratedMedals = 'celebrated_achievement_ids_v1';

  /// On Home Dashboard init / when stats update, check for unlocked medals where is_celebrated == false.
  /// Bulk-Unlock Safeguard:
  /// If there is MORE THAN ONE uncelebrated medal, silently update all lower-tier medals to is_celebrated = true
  /// in the background and ONLY keep the HIGHEST tier medal as is_celebrated = false for the ceremony.
  Future<void> checkUncelebratedMedals(int currentDays) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> celebratedIds =
        prefs.getStringList(_keyCelebratedMedals) ?? <String>[];

    final List<Achievement> unlockedMedals = allAchievements
        .where((Achievement a) => a.isUnlocked(currentDays))
        .toList();

    final List<Achievement> uncelebrated = unlockedMedals
        .where((Achievement a) => !celebratedIds.contains(a.id))
        .toList();

    if (uncelebrated.isEmpty) {
      state = state.copyWith(clearMedal: true, isChecked: true);
      return;
    }

    if (uncelebrated.length == 1) {
      final Achievement medal = uncelebrated.first;
      state = state.copyWith(
        ceremonyMedal: medal,
        isFlipped: false,
        isChecked: true,
      );
      return;
    }

    // Bulk-unlock safeguard: sort by requiredDays ascending
    uncelebrated.sort((Achievement a, Achievement b) =>
        a.requiredDays.compareTo(b.requiredDays));

    final Achievement highestTierMedal = uncelebrated.last;
    final List<Achievement> lowerMedals = uncelebrated
        .where((Achievement a) => a.id != highestTierMedal.id)
        .toList();

    // Silently mark lower-tier medals as celebrated in background
    for (final Achievement lower in lowerMedals) {
      if (!celebratedIds.contains(lower.id)) {
        celebratedIds.add(lower.id);
      }
    }
    await prefs.setStringList(_keyCelebratedMedals, celebratedIds);

    // Keep ONLY the highest tier medal for ceremony
    state = state.copyWith(
      ceremonyMedal: highestTierMedal,
      isFlipped: false,
      isChecked: true,
    );
  }

  void flipMedal() {
    state = state.copyWith(isFlipped: true);
  }

  void debugTriggerCeremony(Achievement medal) {
    state = state.copyWith(
      ceremonyMedal: medal,
      isFlipped: false,
      isChecked: true,
    );
  }

  Future<void> acceptCeremony() async {
    final Achievement? medal = state.ceremonyMedal;
    if (medal != null) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String> celebratedIds =
          prefs.getStringList(_keyCelebratedMedals) ?? <String>[];
      if (!celebratedIds.contains(medal.id)) {
        celebratedIds.add(medal.id);
        await prefs.setStringList(_keyCelebratedMedals, celebratedIds);
      }
    }
    state = state.copyWith(clearMedal: true, isFlipped: false);
  }
}

final StateNotifierProvider<MedalCeremonyNotifier, MedalCeremonyState>
    medalCeremonyNotifierProvider =
    StateNotifierProvider<MedalCeremonyNotifier, MedalCeremonyState>((Ref ref) {
  return MedalCeremonyNotifier();
});
