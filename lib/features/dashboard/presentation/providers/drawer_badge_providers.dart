import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod 2.x Notifier for managing unread notification badge counts
/// with real-time FCM (Firebase Cloud Messaging) synchronization.
class UnreadNotificationsNotifier extends Notifier<int> {
  @override
  int build() {
    _initializeFcmListeners();
    return 0;
  }

  /// Subscribes to FCM foreground and background message streams.
  void _initializeFcmListeners() {
    // 1. Foreground message handler
    FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) {
        incrementFromRemoteMessage(message);
      },
      onError: (Object error) {
        // FCM stream error handled
      },
    );

    // 2. App opened from background notification handler
    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        incrementFromRemoteMessage(message);
      },
      onError: (Object error) {
        // FCM stream error handled
      },
    );

    // 3. Initial message handler when app launches from terminated state
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        incrementFromRemoteMessage(message);
      }
    });
  }

  /// Thread-safe increment based on RemoteMessage payload metadata.
  void incrementFromRemoteMessage(RemoteMessage message) {
    HapticFeedback.lightImpact();
    if (message.data.containsKey('badge') && message.data['badge'] != null) {
      final int? parsedBadge = int.tryParse(message.data['badge'].toString());
      if (parsedBadge != null) {
        state = parsedBadge;
        return;
      }
    }
    state = state + 1;
  }

  void increment([int count = 1]) {
    HapticFeedback.lightImpact();
    state = state + count;
  }

  void markAllAsRead() {
    state = 0;
  }

  set stateValue(int value) {
    state = value;
  }
}

/// Reactive provider for FCM synced urgent notification/SOS alert badge count.
final NotifierProvider<UnreadNotificationsNotifier, int> unreadNotificationsCountProvider =
    NotifierProvider<UnreadNotificationsNotifier, int>(UnreadNotificationsNotifier.new);

/// Reactive provider for unread certificates badge count.
final StateProvider<int> unreadCertificatesCountProvider = StateProvider<int>((Ref ref) => 0);

/// Reactive provider for spotter badge count.
final StateProvider<int> spotterBadgeCountProvider = StateProvider<int>((Ref ref) => 0);
