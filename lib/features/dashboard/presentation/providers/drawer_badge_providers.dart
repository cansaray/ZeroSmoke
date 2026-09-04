import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reactive provider for unread certificates badge count.
final StateProvider<int> unreadCertificatesCountProvider = StateProvider<int>((Ref ref) => 2);

/// Reactive provider for urgent notification/SOS alert badge count.
final StateProvider<int> unreadNotificationsCountProvider = StateProvider<int>((Ref ref) => 1);
