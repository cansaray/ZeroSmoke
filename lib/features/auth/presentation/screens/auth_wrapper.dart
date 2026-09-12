import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'login_screen.dart';
import 'package:zero_smoke/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:zero_smoke/features/dashboard/presentation/screens/main_navigation_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<User?> authState = ref.watch(authStateProvider);

    return authState.when(
      data: (User? user) {
        if (user != null) {
          return const MainNavigationScreen();
        }
        return const LoginScreen();
      },
      loading: () => const SplashScreen(),
      error: (Object e, StackTrace stack) => const LoginScreen(),
    );
  }
}
