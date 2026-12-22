import 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:zero_smoke/core/auth/data/auth_service.dart'
    show AuthService, authServiceProvider, authStateProvider;

/// Offline Local User Class for 100% Offline-First Architecture
class LocalUser {
  final String uid;
  final String displayName;
  final String email;

  const LocalUser({
    this.uid = 'local_user',
    this.displayName = 'Kadir',
    this.email = 'local@user.app',
  });
}

final Provider<LocalUser?> currentUserProvider = Provider<LocalUser?>((Ref ref) {
  return const LocalUser();
});
