import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'login_screen.dart';
import 'package:zero_smoke/features/dashboard/presentation/screens/main_navigation_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user != null) {
      return const MainNavigationScreen();
    }
    return const LoginScreen();
  }
}
