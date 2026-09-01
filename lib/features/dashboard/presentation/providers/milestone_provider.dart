import 'package:flutter_riverpod/flutter_riverpod.dart';

final milestonePulseProvider = StateProvider<bool>((ref) => false);

final milestoneObserverProvider = Provider<void>((ref) {
  // This provider is used to initialize global milestone logic if needed
  return;
});
