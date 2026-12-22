import 'dart:async';
import 'package:flutter/material.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/isar_service.dart';
import '../../features/dashboard/presentation/providers/dashboard_provider.dart';
import 'currency_rate_service.dart';
import 'notification_service.dart';
import 'preferences_service.dart';

/// Centralized service handling coordinated local data resets and resource cleanup.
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

  /// Performs a complete local data reset
  static Future<void> resetLocalData({
    required WidgetRef ref,
    required BuildContext context,
  }) async {
    try {
      await Future.wait<void>(<Future<void>>[
        _safeExecute(() => NotificationService.cancelDailyMoodNotifications(), 'Notification cleanup'),
        _safeExecute(() => CurrencyRateService.clearRatesAndCache(), 'Currency cache eviction'),
        _safeExecute(() => cancelSensorSubscriptions(), 'Sensor subscriptions cancel'),
        _safeExecute(() async {
          final PreferencesService prefs = ref.read(preferencesServiceProvider);
          await prefs.clearAll();

          final isar = await ref.read(isarServiceProvider).db;
          await isar.writeTxn(() async {
            await isar.clear();
          });
          ref.invalidate(dashboardNotifierProvider);
        }, 'Local Database & Preferences Wipe'),
      ]);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(DynamicTranslations.get(Localizations.localeOf(context).languageCode, 'reset_success_msg')),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pushNamedAndRemoveUntil('/', (Route<dynamic> r) => false);
      }
    } catch (e) {
      debugPrint("AuthCleanupService error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${DynamicTranslations.get(Localizations.localeOf(context).languageCode, 'reset_error_msg')}: $e"),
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
