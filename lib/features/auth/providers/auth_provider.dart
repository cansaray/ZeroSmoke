import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

final Provider<AuthService> authServiceProvider = Provider<AuthService>((ProviderRef<AuthService> ref) {
  return AuthService();
});

final StreamProvider<User?> authStateProvider = StreamProvider<User?>((StreamProviderRef<User?> ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final Provider<User?> currentUserProvider = Provider<User?>((ProviderRef<User?> ref) {
  return ref.watch(authServiceProvider).currentUser;
});
