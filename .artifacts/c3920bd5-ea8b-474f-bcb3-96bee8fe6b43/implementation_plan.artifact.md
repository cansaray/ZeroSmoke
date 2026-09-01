# Background Wallpaper Automation Plan

Implement robust background wallpaper updates using `WorkManager` (via `workmanager` Flutter plugin).

## User Review Required

> [!IMPORTANT]
> The background wallpaper update requires the `SET_WALLPAPER` permission in `AndroidManifest.xml`. This has been added to the proposed changes.
> Background rendering uses `dart:ui` in a background isolate. We ensure all resources (images, canvases) are disposed of correctly to prevent memory leaks during background execution.

## Proposed Changes

### Core Background Service

#### [NEW] [background_automation_service.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/services/background_automation_service.dart)
- Manages `Workmanager` task registration and scheduling.
- Handles frequency mapping (hourly, daily, weekly).
- Configures battery and network constraints for Doze mode compliance.

### Native Android Bridge

#### [MODIFY] [WallpaperPlugin.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/android/app/src/main/kotlin/com/zerosmoke/app/WallpaperPlugin.kt)
- Implements `FlutterPlugin` to expose `setWallpaper` to both UI and Background isolates.
- Uses `WallpaperManager` to set Home and Lock screen wallpapers.

#### [MODIFY] [MainActivity.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/android/app/src/main/kotlin/com/zerosmoke/app/MainActivity.kt)
- Registers `WallpaperPlugin` manually in the `FlutterEngine`.

#### [MODIFY] [AndroidManifest.xml](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/android/app/src/main/AndroidManifest.xml)
- Adds `SET_WALLPAPER` permission.

### App Lifecycle & Wiring

#### [MODIFY] [main.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/main.dart)
- Implements `callbackDispatcher` logic for the `wallpaper_update` task.
- Initializes background `ProviderContainer` to access services (Quote, Theme, Generator).

#### [MODIFY] [wallpaper_settings_provider.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/settings/presentation/providers/wallpaper_settings_provider.dart)
- Triggers `BackgroundAutomationService` scheduling on frequency changes.

## Verification Plan

### Manual Verification
1. Open Settings -> Wallpaper Settings.
2. Change Frequency to "Daily".
3. Check debug logs to confirm `Workmanager` registration.
4. Verify the wallpaper changes after the scheduled interval (or trigger via ADB).
5. Ensure the app doesn't crash or drain excessive battery when the task runs in the background.
