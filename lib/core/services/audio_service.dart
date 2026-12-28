import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'sensory_manager.dart';

final Provider<AudioService> audioServiceProvider = Provider<AudioService>((Ref ref) {
  final AudioService service = AudioService();
  ref.onDispose(() => service.dispose());
  return service;
});

class AudioService {
  final AudioPlayer _crisisPlayer = AudioPlayer();
  final AudioPlayer _successPlayer = AudioPlayer();

  AudioService() {
    _crisisPlayer.setReleaseMode(ReleaseMode.stop);
    _successPlayer.setReleaseMode(ReleaseMode.stop);
  }

  /// Plays a low-frequency, deep bass/calming sound for crisis moments.
  Future<void> playCrisisSound() async {
    if (!SensoryManager.instance.isUiSoundsEnabled) return;
    try {
      if (_crisisPlayer.state == PlayerState.playing) {
        await _crisisPlayer.stop();
      }
      await _crisisPlayer.play(AssetSource('audio/crisis.mp3'), volume: 1.0);
    } catch (_) {}
  }

  /// Plays a sharp, satisfying success sound for milestones.
  Future<void> playSuccessSound() async {
    if (!SensoryManager.instance.isUiSoundsEnabled) return;
    try {
      if (_successPlayer.state == PlayerState.playing) {
        await _successPlayer.stop();
      }
      await _successPlayer.play(AssetSource('audio/levelup.wav'), volume: 0.75);
    } catch (_) {}
  }

  /// Plays a soft crystal chime on motivating card transitions.
  Future<void> playTransitionChime() async {
    if (!SensoryManager.instance.isUiSoundsEnabled) return;
    try {
      if (_successPlayer.state == PlayerState.playing) {
        await _successPlayer.stop();
      }
      await _successPlayer.play(AssetSource('audio/chime_soft.wav'), volume: 0.65);
    } catch (_) {}
  }

  /// Plays a warm New Year fanfare + applause sound during confetti celebration.
  Future<void> playCelebrationApplause() async {
    if (!SensoryManager.instance.isUiSoundsEnabled) return;
    try {
      if (_successPlayer.state == PlayerState.playing) {
        await _successPlayer.stop();
      }
      await _successPlayer.play(AssetSource('audio/celebration_applause.wav'), volume: 0.9);
    } catch (_) {}
  }

  /// Plays a satisfying click sound effect.
  Future<void> playWaterDropSound() async {
    if (!SensoryManager.instance.isUiSoundsEnabled) return;
    try {
      if (_successPlayer.state == PlayerState.playing) {
        await _successPlayer.stop();
      }
      await _successPlayer.play(AssetSource('audio/click.wav'), volume: 0.8);
    } catch (_) {}
  }

  void dispose() {
    _crisisPlayer.dispose();
    _successPlayer.dispose();
  }
}
