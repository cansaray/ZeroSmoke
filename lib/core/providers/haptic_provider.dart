import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

final hapticProvider = Provider((ref) => HapticManager());

class HapticManager {
  Future<bool> _canVibrate() async {
    if (kIsWeb) return false;
    try {
      return await Vibration.hasVibrator();
    } catch (_) {
      return false;
    }
  }

  Future<void> light() async => HapticFeedback.lightImpact();
  Future<void> medium() async => HapticFeedback.mediumImpact();
  Future<void> heavy() async => HapticFeedback.heavyImpact();
  Future<void> selection() async => HapticFeedback.selectionClick();
  Future<void> vibrate() async => HapticFeedback.vibrate();

  Future<void> success() async {
    if (await _canVibrate()) {
      Vibration.vibrate(pattern: [0, 50, 100, 50]);
    } else {
      medium();
    }
  }

  Future<void> error() async {
    if (await _canVibrate()) {
      Vibration.vibrate(pattern: [0, 50, 100, 50, 100, 50]);
    } else {
      heavy();
    }
  }
  
  Future<void> heartbeat() async {
    if (await _canVibrate()) {
      Vibration.vibrate(pattern: [0, 100, 200, 100], intensities: [0, 255, 0, 255]);
    } else {
      heavy();
    }
  }

  Future<void> rhythmicPulse(int bpm) async {
    if (await _canVibrate()) {
      final int period = (60000 / bpm).round();
      final int onTime = (period * 0.2).round();
      final int offTime = (period * 0.8).round();
      // 3 nabız atışı
      Vibration.vibrate(
        pattern: [0, onTime, offTime, onTime, offTime, onTime],
        intensities: [0, 255, 0, 255, 0, 255],
      );
    } else {
      heavy();
    }
  }

  /// Kademeli Haptic Feedback: Kullanıcının sigarasız gün sayısına göre titreşim şiddeti ve deseni değişir.
  Future<void> levelUp(int days) async {
    if (await _canVibrate()) {
      if (days >= 365) {
        // Altın Yıl: Görkemli ve uzun ritim
        Vibration.vibrate(pattern: [0, 100, 100, 100, 100, 300], intensities: [0, 128, 0, 180, 0, 255]);
      } else if (days >= 100) {
        // Ustalık: Güçlü çift vuruş
        Vibration.vibrate(pattern: [0, 150, 100, 250], intensities: [0, 200, 0, 255]);
      } else if (days >= 30) {
        // Bir Ay: Net orta şiddet
        Vibration.vibrate(duration: 200, amplitude: 180);
      } else {
        // Başlangıç: Hafif tık
        Vibration.vibrate(duration: 50, amplitude: 100);
      }
    } else {
      days >= 100 ? heavy() : medium();
    }
  }
}
