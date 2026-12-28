import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
export 'package:zero_smoke/core/auth/data/auth_service.dart'
    show AuthService, authServiceProvider, authStateProvider;

/// Offline Local User Class for 100% Offline-First Architecture
class LocalUser {
  final String uid;
  final String displayName;
  final String email;

  const LocalUser({
    this.uid = 'local_user',
    this.displayName = 'Kullanıcı',
    this.email = 'local@user.app',
  });
}

/// Reactive display-name notifier backed by SharedPreferences ('user_full_name').
class UserDisplayNameNotifier extends Notifier<String> {
  static const String _defaultName = 'Kullanıcı';

  @override
  String build() {
    try {
      final PreferencesService prefs = ref.watch(preferencesServiceProvider);
      final String? saved = prefs.savedUserFullName;
      if (saved != null && saved.isNotEmpty) {
        return saved;
      }
    } catch (_) {
      // Fallback for isolated widget tests where preferencesServiceProvider isn't overridden
    }
    _hydrateAsync();
    return _defaultName;
  }

  Future<void> _hydrateAsync() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(PreferencesService.userFullNameKey)?.trim();
      if (saved != null && saved.isNotEmpty && saved != state) {
        state = saved;
      }
    } catch (_) {
      // Non-fatal in test/headless environments
    }
  }

  Future<void> setDisplayName(String name) async {
    final String cleaned = name.trim();
    if (cleaned.isEmpty) return;
    state = cleaned;
    try {
      final PreferencesService prefs = ref.read(preferencesServiceProvider);
      await prefs.setUserFullName(cleaned);
    } catch (_) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(PreferencesService.userFullNameKey, cleaned);
    }
  }
}

final NotifierProvider<UserDisplayNameNotifier, String> userDisplayNameProvider =
    NotifierProvider<UserDisplayNameNotifier, String>(UserDisplayNameNotifier.new);

final Provider<LocalUser?> currentUserProvider = Provider<LocalUser?>((Ref ref) {
  final String displayName = ref.watch(userDisplayNameProvider);
  return LocalUser(displayName: displayName);
});
