import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/urge_log.dart';
import 'crisis_log_provider.dart';

part 'forecasting_provider.g.dart';

@riverpod
class RiskForecastingNotifier extends _$RiskForecastingNotifier {
  @override
  FutureOr<Map<int, double>> build() async {
    final logs = await ref.watch(crisisLogNotifierProvider.future);
    return _calculateHourlyRisk(logs);
  }

  Map<int, double> _calculateHourlyRisk(List<UrgeLog> logs) {
    if (logs.isEmpty) return {};

    // 0-23 saatler için risk skorları
    final Map<int, List<int>> hourlyIntensities = {};
    for (final log in logs) {
      final hour = log.timestamp.hour;
      hourlyIntensities.putIfAbsent(hour, () => []).add(log.intensity);
    }

    final Map<int, double> riskScores = {};
    hourlyIntensities.forEach((hour, intensities) {
      final averageIntensity = intensities.reduce((a, b) => a + b) / intensities.length;
      final frequencyWeight = intensities.length / logs.length;
      
      // Risk Skoru: Ortalama şiddet * (Sıklık ağırlığı + 1)
      riskScores[hour] = (averageIntensity * (1 + frequencyWeight)).clamp(0.0, 10.0);
    });

    return riskScores;
  }

  Future<double> getCurrentRiskScore() async {
    final scores = await future;
    final currentHour = DateTime.now().hour;
    return scores[currentHour] ?? 0.0;
  }
}

@riverpod
String getRiskWarning(GetRiskWarningRef ref, double riskScore) {
  if (riskScore > 8.0) {
    return "DİKKAT: Şu an senin için kritik bir kriz saati! Tetikte ol.";
  } else if (riskScore > 5.0) {
    return "Uyarı: Bu saatlerde genelde kriz yaşıyorsun. Su içmeyi unutma.";
  }
  return "Güvendesin. Disiplinine devam et.";
}
