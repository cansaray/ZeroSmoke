import 'package:flutter/services.dart';

class WallpaperService {
  static const MethodChannel _channel = MethodChannel('com.zerosmoke.app/wallpaper');

  /// Sets the given [imageBytes] as Home and/or Lock screen wallpaper based on flags.
  /// Returns [true] if successful, [false] otherwise.
  static Future<bool> setWallpaper(
    Uint8List imageBytes, {
    bool applyToLockScreen = true,
    bool applyToHomeScreen = false,
  }) async {
    // If both are false, we are in "In-App Only" mode.
    // We return true as the wallpaper is already in the app's visual state (handled by UI).
    if (!applyToLockScreen && !applyToHomeScreen) {
      return true;
    }

    try {
      final bool? result = await _channel.invokeMethod<bool>(
        'setWallpaper',
        <String, Object>{
          'imageBytes': imageBytes,
          'applyToLockScreen': applyToLockScreen,
          'applyToHomeScreen': applyToHomeScreen,
        },
      );
      return result ?? false;
    } on PlatformException catch (_) {
      // debugPrint("Failed to set wallpaper: '${e.message}'.");
      return false;
    }
  }
}
