import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final healthServiceProvider = Provider((ref) => HealthService());

class HealthService {
  final _random = Random();

  /// Kriz anındaki HRV ve Kalp Atış Hızını simüle eder.
  /// Gerçek uygulamada health_kit veya google_fit_api kullanılır.
  Future<Map<String, dynamic>> getCrisisBioMetrics() async {
    // Kriz anında HRV düşer, nabız yükselir.
    await Future.delayed(const Duration(milliseconds: 500)); // Simüle gecikme
    
    return {
      'hrv': 25 + _random.nextDouble() * 20, // 25-45 ms (Düşük HRV)
      'heartRate': 85 + _random.nextInt(30), // 85-115 bpm (Yüksek Nabız)
    };
  }
}
