import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'sensory_manager.dart';

abstract class IHapticService {
  Future<void> selectionClick();
  Future<void> lightImpact();
  Future<void> mediumImpact();
  Future<void> heavyImpact();
  Future<void> heartbeat();
  Future<void> milestoneCelebration({bool isMajor = true});
}

final Provider<IHapticService> hapticServiceProvider = Provider<IHapticService>((ProviderRef<IHapticService> ref) => HapticService());

class HapticService implements IHapticService {
  @override
  Future<void> selectionClick() async => await SensoryManager.instance.triggerHaptic(SensoryHapticType.selection);

  @override
  Future<void> lightImpact() async => await SensoryManager.instance.triggerHaptic(SensoryHapticType.light);

  @override
  Future<void> mediumImpact() async => await SensoryManager.instance.triggerHaptic(SensoryHapticType.medium);

  @override
  Future<void> heavyImpact() async => await SensoryManager.instance.triggerHaptic(SensoryHapticType.heavy);

  @override
  Future<void> heartbeat() async => await SensoryManager.instance.triggerHaptic(SensoryHapticType.heartbeat);

  @override
  Future<void> milestoneCelebration({bool isMajor = true}) async {
    await SensoryManager.instance.triggerHaptic(SensoryHapticType.heavyPattern);
  }
}
