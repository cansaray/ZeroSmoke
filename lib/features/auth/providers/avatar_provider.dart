import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AvatarNotifier extends StateNotifier<String?> {
  AvatarNotifier() : super(null) {
    _loadAvatar();
  }

  static const String _keyAvatar = 'user_avatar_path';

  Future<void> _loadAvatar() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? path = prefs.getString(_keyAvatar);
    if (path != null && File(path).existsSync()) {
      state = path;
    }
  }

  Future<bool> pickAndSaveAvatar(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return false;

      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String localPath = '${appDir.path}/$fileName';

      // Evict old cached photo file
      if (state != null) {
        final File oldFile = File(state!);
        if (oldFile.existsSync()) {
          try {
            await oldFile.delete();
          } catch (_) {}
        }
      }

      final File newFile = await File(image.path).copy(localPath);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAvatar, newFile.path);

      state = newFile.path;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> removeAvatar() async {
    if (state != null) {
      final File oldFile = File(state!);
      if (oldFile.existsSync()) {
        try {
          await oldFile.delete();
        } catch (_) {}
      }
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAvatar);
    state = null;
  }
}

final StateNotifierProvider<AvatarNotifier, String?> userAvatarProvider =
    StateNotifierProvider<AvatarNotifier, String?>((Ref ref) {
  return AvatarNotifier();
});
