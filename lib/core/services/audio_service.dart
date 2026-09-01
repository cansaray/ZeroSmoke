import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AudioService> audioServiceProvider = Provider<AudioService>((ProviderRef<AudioService> ref) {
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
    try {
      if (_crisisPlayer.state == PlayerState.playing) {
        await _crisisPlayer.stop();
      }
      await _crisisPlayer.play(AssetSource('audio/crisis.mp3'), volume: 1.0);
    } catch (e) {
      // Quietly fail if audio fails
      // debugPrint('AudioService: Crisis sound error: $e');
    }
  }

  /// Plays a sharp, satisfying success sound for milestones.
  Future<void> playSuccessSound() async {
    try {
      if (_successPlayer.state == PlayerState.playing) {
        await _successPlayer.stop();
      }
      await _successPlayer.play(AssetSource('audio/success.mp3'), volume: 0.8);
    } catch (e) {
      // debugPrint('AudioService: Success sound error: $e');
    }
  }

  void dispose() {
    _crisisPlayer.dispose();
    _successPlayer.dispose();
  }
}
