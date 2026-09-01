# Biometric Authentication Enhancement Plan

The goal is to implement specific logic for biometric authentication (Fingerprint/Face ID) in the login screen. Biometrics will be proposed only when the "Remember Me" options are not fully active, and it will enable automatic login on subsequent app launches without showing the login form.

## User Review Required

> [!IMPORTANT]
> The auto-login feature will rely on stored credentials in Secure Storage. This is already implemented in `PreferencesService`, but I will ensure it's triggered correctly.

## Proposed Changes

### Feature: Auth

#### [MODIFY] [login_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/auth/presentation/screens/login_screen.dart)
- Refactor `initState` to ensure biometrics are initialized before checking for auto-login.
- Update `_loadPreferences` to hide the login form immediately if biometrics are enabled.
- Update `_showBiometricRequestDialog` to save the current credentials in secure storage when the user enables biometrics.
- Ensure `_authenticateWithBiometrics` correctly handles both branches (success/failure) regarding form visibility.

#### [MODIFY] [main.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/main.dart)
- Explicitly handle the session persistence check to account for biometric status if necessary (though current logic is already largely compatible).

## Verification Plan

### Automated Tests
- I will run `flutter analyze` to ensure no syntax errors.

### Manual Verification
- The user should verify that:
    1. If "Remember Email" or "Remember Password" is off, they are asked for biometrics after login.
    2. If both are on, they are NOT asked.
    3. If they enable biometrics, the next time they open the app, it triggers the biometric prompt (Fingerprint/Face ID) and shows a loader instead of the login form.
    4. Successful biometric auth logs them in automatically.
