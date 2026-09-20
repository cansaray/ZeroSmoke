import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/database/isar_service.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/auth/providers/avatar_provider.dart';
import 'currency_rate_service.dart';
import 'notification_service.dart';

/// Centralized service handling coordinated session teardown and resource cleanup upon sign-out.
class AuthCleanupService {
  static final List<StreamSubscription<dynamic>> _activeSensorSubscriptions = <StreamSubscription<dynamic>>[];

  /// Registers active hardware sensor stream subscriptions for centralized teardown
  static void registerSensorSubscription(StreamSubscription<dynamic> subscription) {
    _activeSensorSubscriptions.add(subscription);
  }

  /// Cancels all registered hardware sensor subscriptions
  static Future<void> cancelSensorSubscriptions() async {
    final List<StreamSubscription<dynamic>> subsToCancel = List<StreamSubscription<dynamic>>.from(_activeSensorSubscriptions);
    _activeSensorSubscriptions.clear();
    for (final StreamSubscription<dynamic> subscription in subsToCancel) {
      try {
        await subscription.cancel();
      } catch (e) {
        debugPrint("Error canceling sensor subscription: $e");
      }
    }
  }

  /// Performs a complete, coordinated session purge upon sign out
  static Future<void> performFullSignOut({
    required WidgetRef ref,
    required BuildContext context,
    bool isAccountDeletion = false,
  }) async {
    try {
      // Execute all cleanup pipelines concurrently via Future.wait
      await Future.wait<void>(<Future<void>>[
        // 1. Cancel scheduled notifications
        _safeExecute(() => NotificationService.cancelDailyMoodNotifications(), 'Notification cleanup'),

        // 2. Evict live and cached exchange rates
        _safeExecute(() => CurrencyRateService.clearRatesAndCache(), 'Currency cache eviction'),

        // 3. Cancel hardware sensor subscriptions
        _safeExecute(() => cancelSensorSubscriptions(), 'Sensor subscriptions cancel'),

        // 4. Wipe Local Database & Preferences on Account Deletion
        _safeExecute(() async {
          if (isAccountDeletion) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.clear(); // Complete reset of all local preferences

            // Clear Isar database Collections
            final isar = await IsarService().db;
            await isar.writeTxn(() async {
              await isar.clear(); // Complete wipe of all Isar local data
            });
          }
        }, 'Local Database & Preferences Wipe'),

        // 5. Sign out of FirebaseAuth & clear Riverpod user state
        _safeExecute(() async {
          if (!isAccountDeletion) {
            await ref.read(authServiceProvider).signOut();
          }
          await ref.read(userAvatarProvider.notifier).removeAvatar();
          ref.invalidate(currentUserProvider);
          ref.invalidate(authStateProvider);
        }, 'Auth & Riverpod session purge'),
      ]);

      if (context.mounted) {
        if (!isAccountDeletion) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Güvenli çıkış yapıldı ve oturum verileri temizlendi."),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        Navigator.of(context).pushNamedAndRemoveUntil('/', (Route<dynamic> r) => false);
      }
    } catch (e) {
      debugPrint("AuthCleanupService error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Çıkış işlemi sırasında bir uyarı oluştu: $e"),
            backgroundColor: Colors.orangeAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  static Future<void> _safeExecute(Future<void> Function() task, String name) async {
    try {
      await task();
    } catch (e) {
      debugPrint("AuthCleanupService [$name] error: $e");
    }
  }
}
