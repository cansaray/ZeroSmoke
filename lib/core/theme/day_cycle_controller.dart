import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/sun_cycle_service.dart';
import 'day_cycle_theme.dart';

/// Zaman dilimi keyframe model dosyası.
class TimeKeyframe {
  /// Gece yarısından itibaren dakika (0 - 1440)
  final int minutesFromMidnight;
  final DayCycleStage stage;
  final DayCycleTheme theme;

  const TimeKeyframe({
    required this.minutesFromMidnight,
    required this.stage,
    required this.theme,
  });
}

/// Günün 24 saatlik döngüsündeki zaman dilimleri arasındaki geçiş verisini tutan veri sınıfı.
class DayCycleThemeState {
  /// Şu anki pürüzsüz harmanlanmış tema
  final DayCycleTheme currentTheme;

  /// İçinde bulunulan ana zaman dilimi stage'i
  final DayCycleStage currentStage;

  /// Yaklaşılan bir sonraki zaman dilimi stage'i
  final DayCycleStage nextStage;

  /// İki zaman dilimi arasındaki yüzdelik ilerleme (0.0 - 1.0)
  final double progress;

  /// Simüle edilmiş zaman aktif mi?
  final bool isSimulated;

  /// Aktif zaman
  final TimeOfDay activeTime;

  const DayCycleThemeState({
    required this.currentTheme,
    required this.currentStage,
    required this.nextStage,
    required this.progress,
    required this.isSimulated,
    required this.activeTime,
  });
}

/// Alias for DayCycleController to support DayCycleThemeManager architecture references
typedef DayCycleThemeManager = DayCycleController;

/// 24 saatlik gün döngüsü temasını dinamik ve pürüzsüz yöneten Controller.
class DayCycleController extends ChangeNotifier {
  Timer? _timer;
  TimeOfDay? _simulatedTime;
  late DayCycleThemeState _state;

  /// Arka plan kontrol sıklığı (Varsayılan: 1 dakika)
  final Duration updateInterval;

  /// 24 Saatlik Zaman Dilimi Keyframe Listesi
  static const List<TimeKeyframe> keyframes = [
    TimeKeyframe(
      minutesFromMidnight: 0, // 00:00
      stage: DayCycleStage.night,
      theme: DayCycleTheme.night,
    ),
    TimeKeyframe(
      minutesFromMidnight: 270, // 04:30
      stage: DayCycleStage.dawn,
      theme: DayCycleTheme.dawn,
    ),
    TimeKeyframe(
      minutesFromMidnight: 360, // 06:00
      stage: DayCycleStage.sunrise,
      theme: DayCycleTheme.sunrise,
    ),
    TimeKeyframe(
      minutesFromMidnight: 450, // 07:30
      stage: DayCycleStage.morning,
      theme: DayCycleTheme.morning,
    ),
    TimeKeyframe(
      minutesFromMidnight: 690, // 11:30
      stage: DayCycleStage.noon,
      theme: DayCycleTheme.noon,
    ),
    TimeKeyframe(
      minutesFromMidnight: 960, // 16:00
      stage: DayCycleStage.goldenHour,
      theme: DayCycleTheme.goldenHour,
    ),
    TimeKeyframe(
      minutesFromMidnight: 1110, // 18:30
      stage: DayCycleStage.sunset,
      theme: DayCycleTheme.sunset,
    ),
    TimeKeyframe(
      minutesFromMidnight: 1185, // 19:45
      stage: DayCycleStage.blueHour,
      theme: DayCycleTheme.blueHour,
    ),
    TimeKeyframe(
      minutesFromMidnight: 1260, // 21:00
      stage: DayCycleStage.twilight,
      theme: DayCycleTheme.twilight,
    ),
    TimeKeyframe(
      minutesFromMidnight: 1440, // 24:00 (00:00)
      stage: DayCycleStage.night,
      theme: DayCycleTheme.night,
    ),
  ];

  SunTimes? _sunTimes;

  DayCycleController({
    this.updateInterval = const Duration(minutes: 1),
    TimeOfDay? initialSimulatedTime,
  }) : _simulatedTime = initialSimulatedTime {
    _updateState();
    _initSunTimes();
    _startPeriodicTimer();
  }

  Future<void> _initSunTimes() async {
    _sunTimes = await SunCycleService.getTodaySunTimes();
    if (_sunTimes != null) {
      _updateState();
      notifyListeners();
    }
  }

  Future<void> syncSunTimes({bool forceRefresh = false}) async {
    _sunTimes = await SunCycleService.getTodaySunTimes(forceRefresh: forceRefresh);
    _updateState();
    notifyListeners();
  }

  /// Mevcut durum
  DayCycleThemeState get state => _state;

  /// Anlık harmanlanmış tema
  DayCycleTheme get currentTheme => _state.currentTheme;

  /// Mevcut stage
  DayCycleStage get currentStage => _state.currentStage;

  /// Bir sonraki stage
  DayCycleStage get nextStage => _state.nextStage;

  /// Geçiş yüzdesi (0.0 - 1.0)
  double get progress => _state.progress;

  /// Simüle edilmiş zaman aktif mi?
  bool get isSimulated => _simulatedTime != null;

  /// Şubandaki simüle edilmiş zaman (varsa)
  TimeOfDay? get simulatedTime => _simulatedTime;

  /// Calculated sun times if available
  SunTimes? get sunTimes => _sunTimes;

  /// Returns effective keyframes (dynamic if real-time sun times are available)
  List<TimeKeyframe> _getEffectiveKeyframes() {
    if (_sunTimes == null) {
      return keyframes;
    }

    final sunriseMinutes = _sunTimes!.sunrise.hour * 60 + _sunTimes!.sunrise.minute;
    final sunsetMinutes = _sunTimes!.sunset.hour * 60 + _sunTimes!.sunset.minute;

    final dawnMinutes = (sunriseMinutes - 90).clamp(180, 420);
    final morningMinutes = (sunriseMinutes + 90).clamp(sunriseMinutes + 30, 720);
    final noonMinutes = ((sunriseMinutes + sunsetMinutes) ~/ 2).clamp(660, 840);
    final goldenMinutes = (sunsetMinutes - 90).clamp(noonMinutes + 30, sunsetMinutes - 15);
    final blueMinutes = (sunsetMinutes + 45).clamp(sunsetMinutes + 15, 1260);
    final twilightMinutes = (sunsetMinutes + 120).clamp(blueMinutes + 15, 1380);

    return [
      const TimeKeyframe(
        minutesFromMidnight: 0,
        stage: DayCycleStage.night,
        theme: DayCycleTheme.night,
      ),
      TimeKeyframe(
        minutesFromMidnight: dawnMinutes,
        stage: DayCycleStage.dawn,
        theme: DayCycleTheme.dawn,
      ),
      TimeKeyframe(
        minutesFromMidnight: sunriseMinutes,
        stage: DayCycleStage.sunrise,
        theme: DayCycleTheme.sunrise,
      ),
      TimeKeyframe(
        minutesFromMidnight: morningMinutes,
        stage: DayCycleStage.morning,
        theme: DayCycleTheme.morning,
      ),
      TimeKeyframe(
        minutesFromMidnight: noonMinutes,
        stage: DayCycleStage.noon,
        theme: DayCycleTheme.noon,
      ),
      TimeKeyframe(
        minutesFromMidnight: goldenMinutes,
        stage: DayCycleStage.goldenHour,
        theme: DayCycleTheme.goldenHour,
      ),
      TimeKeyframe(
        minutesFromMidnight: sunsetMinutes,
        stage: DayCycleStage.sunset,
        theme: DayCycleTheme.sunset,
      ),
      TimeKeyframe(
        minutesFromMidnight: blueMinutes,
        stage: DayCycleStage.blueHour,
        theme: DayCycleTheme.blueHour,
      ),
      TimeKeyframe(
        minutesFromMidnight: twilightMinutes,
        stage: DayCycleStage.twilight,
        theme: DayCycleTheme.twilight,
      ),
      const TimeKeyframe(
        minutesFromMidnight: 1440,
        stage: DayCycleStage.night,
        theme: DayCycleTheme.night,
      ),
    ];
  }

  /// 5 dakikada bir çalışacak arka plan timer'ı başlatır.
  void _startPeriodicTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(updateInterval, (_) {
      // Manuel simülasyon yoksa gerçek zamanı güncelle
      if (_simulatedTime == null) {
        updateTheme();
      }
    });
  }

  /// Zamanı manuel olarak güncelle/hesapla
  void updateTheme() {
    _updateState();
    notifyListeners();
  }

  /// Test veya geliştirme amaçlı elle saat simülasyonu ayarla
  void setSimulatedTime(TimeOfDay? time) {
    _simulatedTime = time;
    updateTheme();
  }

  /// Saat simülasyonunu temizle ve gerçek cihaz saatine geri dön
  void clearSimulatedTime() {
    _simulatedTime = null;
    updateTheme();
  }

  /// Verilen saat ve dakikaya göre 2 zaman dilimi arasındaki yüzdelik ilerlemeyi
  /// ve lerp edilmiş temayı hesaplar.
  void _updateState() {
    final TimeOfDay activeTime = _simulatedTime ?? TimeOfDay.now();
    final double totalCurrentMinutes = activeTime.hour * 60.0 + activeTime.minute;

    final effectiveKeyframes = _getEffectiveKeyframes();

    TimeKeyframe startKeyframe = effectiveKeyframes.first;
    TimeKeyframe endKeyframe = effectiveKeyframes.last;

    for (int i = 0; i < effectiveKeyframes.length - 1; i++) {
      final current = effectiveKeyframes[i];
      final next = effectiveKeyframes[i + 1];

      if (totalCurrentMinutes >= current.minutesFromMidnight &&
          totalCurrentMinutes < next.minutesFromMidnight) {
        startKeyframe = current;
        endKeyframe = next;
        break;
      }
    }

    final double intervalDuration =
        (endKeyframe.minutesFromMidnight - startKeyframe.minutesFromMidnight).toDouble();

    final double progress = intervalDuration > 0
        ? ((totalCurrentMinutes - startKeyframe.minutesFromMidnight) / intervalDuration)
            .clamp(0.0, 1.0)
        : 0.0;

    DayCycleTheme interpolatedTheme = startKeyframe.theme.lerp(
      endKeyframe.theme,
      progress,
    );

    if (_sunTimes != null) {
      interpolatedTheme = interpolatedTheme.copyWith(
        calculatedSunrise: _sunTimes!.sunrise,
        calculatedSunset: _sunTimes!.sunset,
      );
    }

    _state = DayCycleThemeState(
      currentTheme: interpolatedTheme,
      currentStage: startKeyframe.stage,
      nextStage: endKeyframe.stage,
      progress: progress,
      isSimulated: isSimulated,
      activeTime: activeTime,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// =============================================================================
// Riverpod Integration Providers
// =============================================================================

/// DayCycleController için Riverpod Provider'ı
final dayCycleControllerProvider =
    ChangeNotifierProvider<DayCycleController>((ref) {
  return DayCycleController();
});

/// Sadece anlık DayCycleTheme nesnesini dinlemek için Riverpod Provider'ı
final dayCycleThemeProvider = Provider<DayCycleTheme>((ref) {
  return ref.watch(dayCycleControllerProvider).currentTheme;
});

/// DayCycleThemeState durumunu dinlemek için Riverpod Provider'ı
final dayCycleStateProvider = Provider<DayCycleThemeState>((ref) {
  return ref.watch(dayCycleControllerProvider).state;
});
