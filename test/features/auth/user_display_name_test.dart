import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';

void main() {
  test('currentUserProvider reads saved onboarding name and updates reactively', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_full_name': 'Elif',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    const FlutterSecureStorage secureStorage = FlutterSecureStorage();

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        preferencesServiceProvider.overrideWithValue(
          PreferencesService(prefs, secureStorage),
        ),
      ],
    );
    addTearDown(container.dispose);

    // Must read "Elif" immediately from SharedPreferences (never hardcoded "Kadir")
    expect(container.read(currentUserProvider)?.displayName, 'Elif');

    // Updating display name in Edit Settings updates provider & SharedPreferences
    await container.read(userDisplayNameProvider.notifier).setDisplayName('Elif Yılmaz');
    expect(container.read(currentUserProvider)?.displayName, 'Elif Yılmaz');
    expect(prefs.getString('user_full_name'), 'Elif Yılmaz');
  });

  test('currentUserProvider defaults to Kullanıcı when no name is saved', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    const FlutterSecureStorage secureStorage = FlutterSecureStorage();

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        preferencesServiceProvider.overrideWithValue(
          PreferencesService(prefs, secureStorage),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(currentUserProvider)?.displayName, 'Kullanıcı');
  });
}
