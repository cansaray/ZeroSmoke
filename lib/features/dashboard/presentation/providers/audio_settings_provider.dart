import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final customAudioPathProvider = StateNotifierProvider<CustomAudioNotifier, String?>((ref) {
  return CustomAudioNotifier();
});

class CustomAudioNotifier extends StateNotifier<String?> {
  CustomAudioNotifier() : super(null) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString('custom_breathing_audio');
  }

  Future<void> setAudio(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('custom_breathing_audio', path);
    state = path;
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('custom_breathing_audio');
    state = null;
  }
}
