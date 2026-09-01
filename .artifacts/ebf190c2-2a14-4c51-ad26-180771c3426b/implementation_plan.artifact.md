# Implementation Plan - Gyroscope Parallax UI Polish

Implement a 3D parallax depth effect on the Wallpaper Studio screen using device sensor data.

## Proposed Changes

### Build Configuration
#### [MODIFY] [pubspec.yaml](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/pubspec.yaml)
- Add `sensors_plus: ^6.1.1` to dependencies.

### Features - Wallpaper Studio
#### [MODIFY] [wallpaper_studio_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/wallpaper/presentation/screens/wallpaper_studio_screen.dart)
- Integrate `sensors_plus` to track device orientation/tilt.
- Implement a `StreamSubscription` for `gyroscopeEvents`.
- Calculate real-time parallax offsets (X and Y).
- Apply `Transform.translate` to:
    - The Wallpaper Preview (background layer).
    - The Bottom Action Cards (foreground layer).
- Ensure proper lifecycle management by disposing the stream subscription.

## Verification Plan
### Automated Tests
- Build the project using `flutter pub get` to verify dependency resolution.

### Manual Verification
- Deploy to an Android device.
- Tilt the device and observe the slight 3D depth shift on the Wallpaper Studio screen.
- Verify that the app doesn't leak memory by navigating away from the screen multiple times.
