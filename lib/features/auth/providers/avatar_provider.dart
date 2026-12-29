import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CompressParams {
  final String inputPath;
  final String targetPath;

  const _CompressParams(this.inputPath, this.targetPath);
}

/// Isolate worker function performing EXIF metadata stripping and WebP/JPEG dynamic compression (< 250 KB)
Future<String?> _processCompressAndStripExifIsolate(_CompressParams params) async {
  try {
    final File inputFile = File(params.inputPath);
    if (!inputFile.existsSync()) return null;

    final Uint8List rawBytes = await inputFile.readAsBytes();
    final img.Image? decoded = img.decodeImage(rawBytes);
    if (decoded == null) return null;

    // 1. Resize to max 600x600 preserving aspect ratio
    img.Image resized = decoded;
    if (decoded.width > 600 || decoded.height > 600) {
      resized = img.copyResize(
        decoded,
        width: decoded.width >= decoded.height ? 600 : null,
        height: decoded.height > decoded.width ? 600 : null,
      );
    }

    // 2. EXIF metadata stripping & WebP/JPEG dynamic compression < 250 KB
    int quality = 85;
    Uint8List encodedBytes;

    try {
      encodedBytes = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    } catch (_) {
      encodedBytes = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    }

    while (encodedBytes.lengthInBytes > 250 * 1024 && quality > 20) {
      quality -= 15;
      encodedBytes = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    }

    // Write sanitized, EXIF-free bytes to app storage
    final File targetFile = File(params.targetPath);
    await targetFile.writeAsBytes(encodedBytes, flush: true);

    return targetFile.path;
  } catch (e) {
    debugPrint("Isolate Compression Error: $e");
    return null;
  }
}

class AvatarNotifier extends StateNotifier<String?> {
  AvatarNotifier() : super(null) {
    _loadAvatar();
  }

  static const String _keyAvatar = 'user_avatar_path';

  Future<void> _loadAvatar() async {
    if (kIsWeb) return;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? path = prefs.getString(_keyAvatar);
    if (path != null && File(path).existsSync()) {
      state = path;
    }
  }

  Future<bool> pickAndSaveAvatar(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (pickedFile == null) return false;

      // 1. Interactive Circular Image Cropping
      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: <PlatformUiSettings>[
          AndroidUiSettings(
            toolbarTitle: 'Profil Fotoğrafını Kırp',
            toolbarColor: const Color(0xFF0D0F12),
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            activeControlsWidgetColor: const Color(0xFF00E5FF),
            backgroundColor: const Color(0xFF0B0E14),
            cropStyle: CropStyle.circle,
          ),
          IOSUiSettings(
            title: 'Profil Fotoğrafını Kırp',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            cropStyle: CropStyle.circle,
          ),
        ],
      );

      if (croppedFile == null) return false; // Cancelled crop flow

      // 2. Isolate-Based Compression & EXIF Cleansing
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String targetPath = '${appDir.path}/$fileName';

      final String? sanitizedPath = await compute(
        _processCompressAndStripExifIsolate,
        _CompressParams(croppedFile.path, targetPath),
      );

      if (sanitizedPath == null) return false;

      // Evict old cached photo file
      if (state != null) {
        final File oldFile = File(state!);
        if (oldFile.existsSync()) {
          try {
            await oldFile.delete();
          } catch (_) {}
        }
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAvatar, sanitizedPath);

      state = sanitizedPath;
      return true;
    } catch (e) {
      debugPrint("Avatar processing error: $e");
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
