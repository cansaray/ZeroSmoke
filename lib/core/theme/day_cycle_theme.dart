import 'package:flutter/material.dart';

/// Günün 9 farklı zaman dilimini temsil eden enum.
enum DayCycleStage {
  /// Gece (00:00 - 04:30)
  night('Gece', '00:00 - 04:30'),

  /// Şafak (04:30 - 06:00)
  dawn('Şafak', '04:30 - 06:00'),

  /// Gün Doğumu (06:00 - 07:30)
  sunrise('Gün Doğumu', '06:00 - 07:30'),

  /// Kuşluk (07:30 - 11:30)
  morning('Kuşluk', '07:30 - 11:30'),

  /// Öğle (11:30 - 16:00)
  noon('Öğle', '11:30 - 16:00'),

  /// Altın Saat (16:00 - 18:30)
  goldenHour('Altın Saat', '16:00 - 18:30'),

  /// Gün Batımı (18:30 - 19:45)
  sunset('Gün Batımı', '18:30 - 19:45'),

  /// Mavi Saat (19:45 - 21:00)
  blueHour('Mavi Saat', '19:45 - 21:00'),

  /// Geceye Geçiş (21:00 - 00:00)
  twilight('Geceye Geçiş', '21:00 - 00:00');

  final String label;
  final String timeRange;

  const DayCycleStage(this.label, this.timeRange);
}

/// Günün saatine göre (24 saatlik döngü) dinamik olarak değişen tema extension'ı.
@immutable
class DayCycleTheme extends ThemeExtension<DayCycleTheme> {
  /// Zemin tepe rengi
  final Color topSkyColor;

  /// Zemin ufuk rengi
  final Color horizonColor;

  /// Işık / ambiyans tonu
  final Color ambientColor;

  /// Birincil metin rengi (taban değer)
  final Color _textPrimary;

  /// İkincil metin rengi (taban değer)
  final Color _textSecondary;

  /// Buton ve vurgu rengi
  final Color accentColor;

  const DayCycleTheme({
    required this.topSkyColor,
    required this.horizonColor,
    required this.ambientColor,
    required Color textPrimary,
    required Color textSecondary,
    required this.accentColor,
  })  : _textPrimary = textPrimary,
        _textSecondary = textSecondary;

  /// Gündüz / açık faz kontrolü (Luminance > 0.30)
  bool get isLightPhase => topSkyColor.computeLuminance() > 0.30;

  /// Dinamik birincil metin rengi (High-Contrast)
  Color get textPrimary => isLightPhase ? const Color(0xFF0F172A) : Colors.white;

  /// Dinamik ikincil metin rengi
  Color get textSecondary => isLightPhase ? const Color(0xFF334155) : Colors.white70;

  /// Dynamic accent text color for counter headings and icons
  Color get accentText => isLightPhase ? const Color(0xFF0284C7) : const Color(0xFF38BDF8);

  /// Dinamik yumuşak vurgu rengi
  Color get accentSubtle => isLightPhase ? const Color(0xFF0284C7) : accentColor;

  /// Dinamik kart üst etiket rengi
  Color get labelColor => isLightPhase ? const Color(0xFF0284C7) : accentColor;

  /// Dinamik büyük başlık / sayaç metin rengi
  Color get displayTextColor => isLightPhase ? const Color(0xFF0284C7) : const Color(0xFF38BDF8);

  /// High-contrast deep sapphire for the counter main title
  Color get displayAccent => isLightPhase ? const Color(0xFF0A2540) : accentColor;

  /// Clear teal/petrol blue for counter sub-headings / badges
  Color get badgeLabelColor => isLightPhase ? const Color(0xFF0F766E) : accentColor;

  /// Glass card background color
  Color get glassCardColor => isLightPhase
      ? Colors.white.withValues(alpha: 0.55)
      : Colors.black.withValues(alpha: 0.40);

  /// Glass card border color
  Color get glassBorderColor => isLightPhase
      ? Colors.white.withValues(alpha: 0.45)
      : Colors.white.withValues(alpha: 0.15);

  // ===========================================================================
  // Static Presets (9 Zaman Dilimi)
  // ===========================================================================

  /// Gece (00:00 - 04:30)
  static const DayCycleTheme night = DayCycleTheme(
    topSkyColor: Color(0xFF0B1026),
    horizonColor: Color(0xFF1B2735),
    ambientColor: Color(0xFF101935),
    textPrimary: Color(0xFFF0F4F8),
    textSecondary: Color(0xFF94A3B8),
    accentColor: Color(0xFF38BDF8),
  );

  /// Şafak (04:30 - 06:00)
  static const DayCycleTheme dawn = DayCycleTheme(
    topSkyColor: Color(0xFF1E1F4B),
    horizonColor: Color(0xFFF39060),
    ambientColor: Color(0xFF7D5BA6),
    textPrimary: Color(0xFFFFF7ED),
    textSecondary: Color(0xFFCBD5E1),
    accentColor: Color(0xFFFDBA74),
  );

  /// Gün Doğumu (06:00 - 07:30)
  static const DayCycleTheme sunrise = DayCycleTheme(
    topSkyColor: Color(0xFF4A69BB),
    horizonColor: Color(0xFFFFA066),
    ambientColor: Color(0xFFFFE29F),
    textPrimary: Color(0xFF1E293B),
    textSecondary: Color(0xFF475569),
    accentColor: Color(0xFF0284C7),
  );

  /// Kuşluk (07:30 - 11:30)
  static const DayCycleTheme morning = DayCycleTheme(
    topSkyColor: Color(0xFF4B90E2),
    horizonColor: Color(0xFFBDE0FE),
    ambientColor: Color(0xFFE8F4FD),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    accentColor: Color(0xFF2563EB),
  );

  /// Öğle (11:30 - 16:00)
  static const DayCycleTheme noon = DayCycleTheme(
    topSkyColor: Color(0xFF1E70BF),
    horizonColor: Color(0xFF87CEEB),
    ambientColor: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF090D16),
    textSecondary: Color(0xFF1E293B),
    accentColor: Color(0xFF1D4ED8),
  );

  /// Altın Saat (16:00 - 18:30)
  static const DayCycleTheme goldenHour = DayCycleTheme(
    topSkyColor: Color(0xFF3A6073),
    horizonColor: Color(0xFFF1A153),
    ambientColor: Color(0xFFFFA45B),
    textPrimary: Color(0xFF1C1917),
    textSecondary: Color(0xFF44403C),
    accentColor: Color(0xFFC2410C),
  );

  /// Gün Batımı (18:30 - 19:45)
  static const DayCycleTheme sunset = DayCycleTheme(
    topSkyColor: Color(0xFF2C3E50),
    horizonColor: Color(0xFFE65C00),
    ambientColor: Color(0xFFF857A6),
    textPrimary: Color(0xFFFEF3C7),
    textSecondary: Color(0xFFFDE68A),
    accentColor: Color(0xFF38BDF8),
  );

  /// Mavi Saat (19:45 - 21:00)
  static const DayCycleTheme blueHour = DayCycleTheme(
    topSkyColor: Color(0xFF151B3B),
    horizonColor: Color(0xFF4B2555),
    ambientColor: Color(0xFF332440),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    accentColor: Color(0xFFF472B6),
  );

  /// Geceye Geçiş (21:00 - 00:00)
  static const DayCycleTheme twilight = DayCycleTheme(
    topSkyColor: Color(0xFF0D1424),
    horizonColor: Color(0xFF111E38),
    ambientColor: Color(0xFF080E1A),
    textPrimary: Color(0xFFE2E8F0),
    textSecondary: Color(0xFF64748B),
    accentColor: Color(0xFF818CF8),
  );

  // ===========================================================================
  // Map / Time Lookup Helpers
  // ===========================================================================

  /// Bütün aşamalar ve temalarının eşlemesi.
  static const Map<DayCycleStage, DayCycleTheme> stageMap = {
    DayCycleStage.night: DayCycleTheme.night,
    DayCycleStage.dawn: DayCycleTheme.dawn,
    DayCycleStage.sunrise: DayCycleTheme.sunrise,
    DayCycleStage.morning: DayCycleTheme.morning,
    DayCycleStage.noon: DayCycleTheme.noon,
    DayCycleStage.goldenHour: DayCycleTheme.goldenHour,
    DayCycleStage.sunset: DayCycleTheme.sunset,
    DayCycleStage.blueHour: DayCycleTheme.blueHour,
    DayCycleStage.twilight: DayCycleTheme.twilight,
  };

  /// Verilen [dateTime] veya [timeOfDay] değerinin gece yarısından itibaren toplam dakikasına göre
  /// [DayCycleStage] aşamasını tespit eder.
  static DayCycleStage stageFromTime({int? hour, int? minute, DateTime? dateTime}) {
    final int h = hour ?? dateTime?.hour ?? DateTime.now().hour;
    final int m = minute ?? dateTime?.minute ?? DateTime.now().minute;
    final int totalMinutes = h * 60 + m;

    if (totalMinutes < 270) {
      // 00:00 - 04:30
      return DayCycleStage.night;
    } else if (totalMinutes < 360) {
      // 04:30 - 06:00
      return DayCycleStage.dawn;
    } else if (totalMinutes < 450) {
      // 06:00 - 07:30
      return DayCycleStage.sunrise;
    } else if (totalMinutes < 690) {
      // 07:30 - 11:30
      return DayCycleStage.morning;
    } else if (totalMinutes < 960) {
      // 11:30 - 16:00
      return DayCycleStage.noon;
    } else if (totalMinutes < 1110) {
      // 16:00 - 18:30
      return DayCycleStage.goldenHour;
    } else if (totalMinutes < 1185) {
      // 18:30 - 19:45
      return DayCycleStage.sunset;
    } else if (totalMinutes < 1260) {
      // 19:45 - 21:00
      return DayCycleStage.blueHour;
    } else {
      // 21:00 - 24:00
      return DayCycleStage.twilight;
    }
  }

  /// Verilen zamana karşılık gelen [DayCycleTheme] örneğini döndüren factory/statik metot.
  factory DayCycleTheme.ofTime({int? hour, int? minute, DateTime? dateTime}) {
    final stage = stageFromTime(hour: hour, minute: minute, dateTime: dateTime);
    return stageMap[stage]!;
  }

  /// [BuildContext] üzerinden `Theme.of(context).extension<DayCycleTheme>()` erişimi sağlar.
  static DayCycleTheme? of(BuildContext context) {
    return Theme.of(context).extension<DayCycleTheme>();
  }

  /// Varsayılan fallback teması ([DayCycleTheme.night]).
  static DayCycleTheme fallback() => night;

  // ===========================================================================
  // ThemeExtension Overrides
  // ===========================================================================

  @override
  DayCycleTheme copyWith({
    Color? topSkyColor,
    Color? horizonColor,
    Color? ambientColor,
    Color? textPrimary,
    Color? textSecondary,
    Color? accentColor,
  }) {
    return DayCycleTheme(
      topSkyColor: topSkyColor ?? this.topSkyColor,
      horizonColor: horizonColor ?? this.horizonColor,
      ambientColor: ambientColor ?? this.ambientColor,
      textPrimary: textPrimary ?? _textPrimary,
      textSecondary: textSecondary ?? _textSecondary,
      accentColor: accentColor ?? this.accentColor,
    );
  }

  @override
  DayCycleTheme lerp(ThemeExtension<DayCycleTheme>? other, double t) {
    if (other is! DayCycleTheme) {
      return this;
    }

    return DayCycleTheme(
      topSkyColor: Color.lerp(topSkyColor, other.topSkyColor, t) ?? topSkyColor,
      horizonColor: Color.lerp(horizonColor, other.horizonColor, t) ?? horizonColor,
      ambientColor: Color.lerp(ambientColor, other.ambientColor, t) ?? ambientColor,
      textPrimary: Color.lerp(_textPrimary, other._textPrimary, t) ?? _textPrimary,
      textSecondary: Color.lerp(_textSecondary, other._textSecondary, t) ?? _textSecondary,
      accentColor: Color.lerp(accentColor, other.accentColor, t) ?? accentColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DayCycleTheme &&
        other.topSkyColor == topSkyColor &&
        other.horizonColor == horizonColor &&
        other.ambientColor == ambientColor &&
        other._textPrimary == _textPrimary &&
        other._textSecondary == _textSecondary &&
        other.accentColor == accentColor;
  }

  @override
  int get hashCode {
    return Object.hash(
      topSkyColor,
      horizonColor,
      ambientColor,
      _textPrimary,
      _textSecondary,
      accentColor,
    );
  }
}
