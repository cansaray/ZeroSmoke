import 'package:workmanager/workmanager.dart';
import '../../features/settings/presentation/providers/wallpaper_settings_provider.dart';

class BackgroundAutomationService {
  static const String wallpaperTaskName = "wallpaper_update";
  static const String wallpaperUniqueName = "com.zerosmoke.app.wallpaper_task";

  /// Initializes and schedules background tasks based on user settings.
  static Future<void> scheduleWallpaperUpdate(WallpaperFrequency frequency) async {
    // Cancel existing tasks first
    await Workmanager().cancelByUniqueName(wallpaperUniqueName);

    if (frequency == WallpaperFrequency.none) return;

    Duration interval;
    switch (frequency) {
      case WallpaperFrequency.hourly:
        interval = const Duration(hours: 1);
        break;
      case WallpaperFrequency.daily:
        interval = const Duration(days: 1);
        break;
      case WallpaperFrequency.weekly:
        interval = const Duration(days: 7);
        break;
      default:
        interval = const Duration(days: 1);
    }

    await Workmanager().registerPeriodicTask(
      wallpaperUniqueName,
      wallpaperTaskName,
      frequency: interval,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(
        networkType: NetworkType.notRequired,
        requiresBatteryNotLow: true,
        requiresDeviceIdle: false,
      ),
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 10),
    );
  }
}
