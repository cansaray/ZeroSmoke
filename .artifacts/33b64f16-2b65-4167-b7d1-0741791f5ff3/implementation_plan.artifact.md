# Biometric Authentication Logic Update

Update the biometric authentication flow to trigger earlier, show the request dialog immediately after login under specific conditions, and skip the login UI if biometric login is already enabled.

## Proposed Changes

### 1. [Preferences Service](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/services/preferences_service.dart)
- No changes needed, existing methods `setBiometricEnabled` and `setHasAskedBiometric` are sufficient.

### 2. [Login Screen](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/auth/presentation/screens/login_screen.dart)
- [MODIFY] Update `_loadPreferences` to handle the "skip login UI" requirement. If `biometricEnabled` is true, it will attempt authentication while showing a minimal UI (just the logo/background) instead of the full form.
- [MODIFY] Update `_submit` to show the biometric request dialog immediately after successful login if:
    - Biometrics are supported and not already enabled.
    - The user hasn't been asked before (`hasAskedBiometric == false`).
    - **Condition**: At least one of "Remember Email" or "Remember Password" is NOT enabled (user's specific request).
- [NEW] Move `_showBiometricRequestDialog` logic from `MainNavigationScreen` to `LoginScreen`.

### 3. [Main Navigation Screen](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/screens/main_navigation_screen.dart)
- [MODIFY] Remove `_checkBiometricPrompt` and `_showBiometricRequestDialog` as they will now be handled in the `LoginScreen` or during the login flow.

## Verification Plan

### Manual Verification
1. **New User Login**: Login without checking "Remember Me" for both fields. Verify that the biometric request dialog appears immediately after clicking "SİSTEME GİRİŞ YAP".
2. **Accept Biometrics**: Accept the prompt, logout, and restart the app. Verify that the biometric prompt appears without showing the login form.
3. **Decline Biometrics**: Decline the prompt. Verify it doesn't ask again on subsequent logins.
4. **Already Remembered**: Login with both "Remember Email" and "Remember Password" enabled. Verify the biometric prompt does NOT appear.
