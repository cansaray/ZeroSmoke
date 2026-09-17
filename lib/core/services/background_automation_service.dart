import 'package:workmanager/workmanager.dart';

class BackgroundAutomationService {
  static const String wallpaperUniqueName = "com.nefesplus.app.wallpaper_task";

  /// Cancels legacy wallpaper tasks.
  static Future<void> cancelLegacyTasks() async {
    try {
      await Workmanager().cancelByUniqueName(wallpaperUniqueName);
    } catch (_) {}
  }
}
