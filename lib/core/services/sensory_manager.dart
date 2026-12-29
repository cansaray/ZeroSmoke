import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import 'preferences_service.dart';

enum SensoryHapticType {
  selection,
  light,
  medium,
  heavy,
  heartbeat,
  heavyPattern,
}

final Provider<SensoryManager> sensoryManagerProvider = Provider<SensoryManager>((ProviderRef<SensoryManager> ref) {
  final PreferencesService prefService = ref.watch(preferencesServiceProvider);
  SensoryManager.instance.initialize(prefService);
  return SensoryManager.instance;
});

class SensoryManager {
  static final SensoryManager _instance = SensoryManager._internal();
  static SensoryManager get instance => _instance;

  SensoryManager._internal() {
    _clickPlayer.setReleaseMode(ReleaseMode.stop);
    _metallicPlayer.setReleaseMode(ReleaseMode.stop);
    _levelUpPlayer.setReleaseMode(ReleaseMode.stop);
  }

  PreferencesService? _prefService;

  final AudioPlayer _clickPlayer = AudioPlayer();
  final AudioPlayer _metallicPlayer = AudioPlayer();
  final AudioPlayer _levelUpPlayer = AudioPlayer();

  void initialize(PreferencesService prefService) {
    _prefService = prefService;
  }

  bool get isHapticsEnabled => _prefService?.hapticsEnabled ?? true;
  bool get isUiSoundsEnabled => _prefService?.uiSoundsEnabled ?? true;

  /// Plays a subtle futuristic "click/whoosh" sound for menu navigations.
  Future<void> playClickSound() async {
    if (!isUiSoundsEnabled) return;
    try {
      if (_clickPlayer.state == PlayerState.playing) {
        await _clickPlayer.stop();
      }
      await _clickPlayer.play(AssetSource('audio/click.wav'), volume: 0.6);
    } catch (_) {}
  }

  /// Plays a heavy metallic sound for unlocking medals or flipping cards.
  Future<void> playMetallicSound() async {
    if (!isUiSoundsEnabled) return;
    try {
      if (_metallicPlayer.state == PlayerState.playing) {
        await _metallicPlayer.stop();
      }
      await _metallicPlayer.play(AssetSource('audio/metallic.wav'), volume: 0.85);
    } catch (_) {}
  }

  /// Plays a distinct "Level Up" synth sound for Day-Turn celebrations.
  Future<void> playLevelUpSound() async {
    if (!isUiSoundsEnabled) return;
    try {
      if (_levelUpPlayer.state == PlayerState.playing) {
        await _levelUpPlayer.stop();
      }
      await _levelUpPlayer.play(AssetSource('audio/levelup.wav'), volume: 0.95);
    } catch (_) {}
  }

  /// Triggers a haptic feedback effect if haptics are enabled in Settings.
  Future<void> triggerHaptic(SensoryHapticType type) async {
    if (!isHapticsEnabled) return;
    try {
      switch (type) {
        case SensoryHapticType.selection:
          await HapticFeedback.selectionClick();
          break;
        case SensoryHapticType.light:
          await HapticFeedback.lightImpact();
          break;
        case SensoryHapticType.medium:
          await HapticFeedback.mediumImpact();
          break;
        case SensoryHapticType.heavy:
          await HapticFeedback.heavyImpact();
          break;
        case SensoryHapticType.heartbeat:
          if (!kIsWeb && await Vibration.hasVibrator()) {
            await Vibration.vibrate(
              pattern: <int>[0, 100, 200, 100, 500, 100, 200, 100],
              intensities: <int>[0, 255, 0, 255, 0, 255, 0, 255],
            );
          } else {
            await HapticFeedback.heavyImpact();
          }
          break;
        case SensoryHapticType.heavyPattern:
          if (!kIsWeb && await Vibration.hasVibrator()) {
            await Vibration.vibrate(
              pattern: <int>[0, 150, 100, 250, 100, 400],
              intensities: <int>[0, 255, 0, 255, 0, 255],
            );
          } else {
            await HapticFeedback.heavyImpact();
          }
          break;
      }
    } catch (_) {}
  }

  /// Convenient helper for menu navigation
  Future<void> playMenuNavigation() async {
    await playClickSound();
    await triggerHaptic(SensoryHapticType.light);
  }

  /// Convenient helper for flipping cards or unlocking medals
  Future<void> playCardFlipOrUnlock() async {
    await playMetallicSound();
    await triggerHaptic(SensoryHapticType.medium);
  }

  /// Convenient helper for Day-Turn celebration
  Future<void> triggerDayTurnCelebration() async {
    await playLevelUpSound();
    await triggerHaptic(SensoryHapticType.heavyPattern);
  }

  void dispose() {
    _clickPlayer.dispose();
    _metallicPlayer.dispose();
    _levelUpPlayer.dispose();
  }
}
