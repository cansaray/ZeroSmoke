# Fix Build Error in main_navigation_screen.dart

The build is failing due to multiple Dart errors in `lib/features/dashboard/presentation/screens/main_navigation_screen.dart`. These include a broken import path, undefined identifiers, and malformed class structure.

## Proposed Changes

### Dashboard Feature

#### [MODIFY] [main_navigation_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/screens/main_navigation_screen.dart)

- Fix the relative import for `certificate_model.dart` by adding the missing level (from `../../` to `../../../`).
- Move `_buildDrawerItem` method inside the `_MainNavigationScreenState` class so it can access the `ref` property.
- Remove the extra closing brace at the end of the file and ensure `_CertificatesModal` is properly scoped as a top-level widget.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure all 8 issues are resolved.
- Run `flutter build bundle` (or similar) to verify the build failure is gone.

### Manual Verification
- Deploy to an Android device/emulator to verify the main navigation and the certificates modal work as expected.
