import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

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
  Future<void> selectionClick() async => await HapticFeedback.selectionClick();

  @override
  Future<void> lightImpact() async => await HapticFeedback.lightImpact();

  @override
  Future<void> mediumImpact() async => await HapticFeedback.mediumImpact();

  @override
  Future<void> heavyImpact() async => await HapticFeedback.heavyImpact();

  @override
  Future<void> heartbeat() async {
    if (await Vibration.hasVibrator() ?? false) {
      await Vibration.vibrate(
        pattern: <int>[0, 100, 200, 100, 500, 100, 200, 100],
        intensities: <int>[0, 255, 0, 255, 0, 255, 0, 255],
      );
    } else {
      await heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      await heavyImpact();
    }
  }

  @override
  Future<void> milestoneCelebration({bool isMajor = true}) async {
    if (await Vibration.hasVibrator() ?? false) {
      if (isMajor) {
        await Vibration.vibrate(
          pattern: <int>[0, 200, 100, 200, 100, 400],
          intensities: <int>[0, 255, 0, 255, 0, 255],
        );
      } else {
        await Vibration.vibrate(
          pattern: <int>[0, 100, 50, 100],
          intensities: <int>[0, 180, 0, 180],
        );
      }
    } else {
      await heavyImpact();
    }
  }
}
