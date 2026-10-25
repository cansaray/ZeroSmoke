import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

class FocusModeNotifier extends Notifier<bool> {
  StreamSubscription? _accelerometerSubscription;
  DateTime _lastAccelTime = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  bool build() {
    ref.onDispose(() {
      stopListening();
    });
    return false;
  }

  void startListening() {
    if (_accelerometerSubscription != null) return;
    
    _accelerometerSubscription = accelerometerEvents.listen(
      (AccelerometerEvent event) {
        final DateTime now = DateTime.now();
        if (now.difference(_lastAccelTime).inMilliseconds < 200) return;
        _lastAccelTime = now;

        final bool isFaceDown = event.z < -8.5;
        if (state != isFaceDown) {
          state = isFaceDown;
          if (isFaceDown) {
            HapticFeedback.vibrate();
          }
        }
      },
      onError: (Object error) {
        debugPrint("Accelerometer sensor stream error handled: $error");
      },
      cancelOnError: false,
    );
  }

  void stopListening() {
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
    state = false;
  }
}

final isFocusModeProvider = NotifierProvider<FocusModeNotifier, bool>(() {
  return FocusModeNotifier();
});
