import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/services/health_service.dart';
import '../../domain/models/urge_log.dart';
import 'forecasting_provider.dart';

part 'crisis_log_provider.g.dart';

@riverpod
class CrisisLogNotifier extends _$CrisisLogNotifier {
  @override
  FutureOr<List<UrgeLog>> build() async {
    final isar = ref.watch(isarServiceProvider);
    return await isar.getUrgeLogs();
  }

  Future<void> logUrge({
    required int intensity,
    String? trigger,
    String? notes,
    String? sleepQuality,
  }) async {
    final isar = ref.read(isarServiceProvider);
    final health = ref.read(healthServiceProvider);
    
    // Bio-Feedback Sync
    final bioMetrics = await health.getCrisisBioMetrics();
    
    // AI Forecasting Risk Score
    final riskScore = await ref.read(riskForecastingNotifierProvider.notifier).getCurrentRiskScore();
    
    // AI Sentiment Analysis (Mock)
    final sentiment = _analyzeSentiment(notes);
    
    // Mock Environmental Data
    final weather = _getMockWeather();
    final location = _getMockLocation();

    final log = UrgeLog()
      ..timestamp = DateTime.now()
      ..intensity = intensity
      ..trigger = trigger
      ..notes = notes
      ..sentiment = sentiment
      ..weather = weather
      ..location = location
      ..sleepQuality = sleepQuality
      ..hrv = bioMetrics['hrv']
      ..heartRate = bioMetrics['heartRate']
      ..riskScore = riskScore;

    await isar.logUrge(log);
    
    // Refresh state
    state = AsyncData(await isar.getUrgeLogs());
  }

  String _analyzeSentiment(String? text) {
    if (text == null || text.isEmpty) return "Neutral";
    final lowercase = text.toLowerCase();
    
    if (lowercase.contains("stres") || lowercase.contains("kızgın") || lowercase.contains("öfke")) {
      return "Öfkeli";
    }
    if (lowercase.contains("üzgün") || lowercase.contains("yalnız") || lowercase.contains("mutsuz")) {
      return "Hüzünlü";
    }
    if (lowercase.contains("mutlu") || lowercase.contains("heyecan")) {
      return "Pozitif";
    }
    
    return "Neutral";
  }

  String _getMockWeather() {
    final weathers = ["Güneşli", "Bulutlu", "Yağmurlu", "Fırtınalı"];
    return weathers[DateTime.now().hour % weathers.length];
  }

  String _getMockLocation() {
    final locations = ["Ev", "İş", "Dışarı", "Sosyal Ortam"];
    return locations[DateTime.now().minute % locations.length];
  }
}

@riverpod
String getCrisisToolkitRecommendation(GetCrisisToolkitRecommendationRef ref, String sentiment) {
  switch (sentiment) {
    case "Öfkeli":
      return "Şu an öfkelisin. 5 dakikalık derin nefes egzersizi (SOS Uzun Basış) sinir sistemini yatıştıracaktır.";
    case "Hüzünlü":
      return "Yalnız veya üzgün hissetmen normal. Bir arkadaşını ara veya 'Dream Chest' hedefini hatırla.";
    case "Pozitif":
      return "Bu enerjini koru! Bir bardak soğuk su iç ve bu anın tadını çıkar.";
    default:
      return "3 dakika bekle. Bu istek geçecek. Sen çok güçlüsün.";
  }
}
