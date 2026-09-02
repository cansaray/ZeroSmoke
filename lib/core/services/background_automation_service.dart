import 'package:workmanager/workmanager.dart';

class BackgroundAutomationService {
  static const String wallpaperUniqueName = "com.zerosmoke.app.wallpaper_task";

  /// Cancels legacy wallpaper tasks.
  static Future<void> cancelLegacyTasks() async {
    try {
      await Workmanager().cancelByUniqueName(wallpaperUniqueName);
    } catch (_) {}
  }
}
