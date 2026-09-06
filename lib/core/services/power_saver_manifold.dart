import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Power-Mode Adaptive Frame Rate Coordinator
class PowerSaverManifold {
  static final PowerSaverManifold instance = PowerSaverManifold._();

  PowerSaverManifold._();

  bool _isPowerSaverActive = false;

  bool get isPowerSaverActive => _isPowerSaverActive;

  /// Clamps target FPS (60 FPS vs 30 FPS in Low Power Mode)
  int get targetFrameRate => _isPowerSaverActive ? 30 : 60;

  /// Throttled ticker interval duration (16ms vs 33ms)
  Duration get tickerInterval =>
      _isPowerSaverActive ? const Duration(milliseconds: 33) : const Duration(milliseconds: 16);

  void setPowerSaverMode(bool active) {
    _isPowerSaverActive = active;
  }
}

final powerSaverProvider = StateProvider<bool>((ref) {
  return PowerSaverManifold.instance.isPowerSaverActive;
});
