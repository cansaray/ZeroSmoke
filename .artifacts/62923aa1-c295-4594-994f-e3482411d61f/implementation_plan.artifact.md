# Native Android Wallpaper Bridge Implementation Plan

Implement a platform bridge to allow the Flutter app to set the device wallpaper (Home and Lock screens) using native Android APIs.

## Proposed Changes

### [Component] Android Native

#### [MODIFY] [AndroidManifest.xml](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/android/app/src/main/AndroidManifest.xml)
- Add `android.permission.SET_WALLPAPER` permission.

#### [MODIFY] [MainActivity.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/android/app/src/main/kotlin/com/zerosmoke/app/MainActivity.kt)
- Register `MethodChannel` with name `com.zerosmoke.app/wallpaper`.
- Implement `setWallpaper` logic using `WallpaperManager`.
- Support both Home Screen and Lock Screen.
- Handle bitmap conversion and potential exceptions.

### [Component] Flutter Service

#### [NEW] [wallpaper_service.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/services/wallpaper_service.dart)
- Create `WallpaperService` class to encapsulate the `MethodChannel` interaction.
- Provide a `setWallpaper(Uint8List bytes)` method.

## Verification Plan

### Automated Tests
- N/A (Platform specific UI/System interaction is hard to unit test without mocks, will rely on manual verification).

### Manual Verification
- Deploy the app to an Android emulator/device.
- Trigger the wallpaper setting logic (e.g., from a test button in the UI, if available, or during a specific flow).
- Verify that both the home screen and lock screen wallpapers are updated with the provided image.
