import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/day_cycle_theme.dart';
import '../theme/day_cycle_controller.dart';

/// Geçiş saatlerinde zeminle metin çakışmasını engellemek için hafif gölge stili
const List<Shadow> kDayCycleTextShadows = [
  Shadow(
    offset: Offset(0, 1),
    blurRadius: 4.0,
    color: Color(0x40000000), // Siyah %25 opaklık
  ),
];

/// Günün 24 saatlik ritmine göre arka planı pürüzsüz değişen tam ekran Scaffold.
class DayCycleScaffold extends ConsumerWidget {
  final String title;
  final String subtitle;
  final String ctaText;
  final VoidCallback? onCtaPressed;
  final Widget? body;

  const DayCycleScaffold({
    super.key,
    this.title = 'Sonsuz Gökyüzü Döngüsü',
    this.subtitle =
        'Günün 24 saatlik ritmine uyum sağlayan dinamik renk paleti ve atmosferik tema sistemi.',
    this.ctaText = 'Keşfetmeye Başla',
    this.onCtaPressed,
    this.body,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dayCycleStateProvider);
    final theme = state.currentTheme;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.topSkyColor,
              theme.horizonColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Üst Bar / Başlık
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ZeroSmoke',
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        shadows: kDayCycleTextShadows,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.ambientColor.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.textPrimary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time_filled_rounded,
                            size: 16,
                            color: theme.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatTimeOfDay(state.activeTime),
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              shadows: kDayCycleTextShadows,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Ana İçerik
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Başlık
                      Text(
                        title,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          shadows: kDayCycleTextShadows,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Alt açıklama
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 16,
                          height: 1.5,
                          shadows: kDayCycleTextShadows,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // CTA Butonu
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: onCtaPressed ?? () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.accentColor,
                            foregroundColor: _getContrastTextColor(theme.accentColor),
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            ctaText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Özel Ekran İçeriği (opsiyonel)
                      if (body != null) body!,

                      // İnteraktif Zaman Kontrol Kartı
                      const DayCycleTimeControlCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static Color _getContrastTextColor(Color background) {
    final double brightness =
        (background.red * 299 + background.green * 587 + background.blue * 114) / 1000;
    return brightness > 128 ? Colors.black : Colors.white;
  }
}

/// Genel Ayarlar menüsünde veya test ekranlarında saati 1 saat ileri/geri sarabileceğimiz,
/// Slider ile 00:00 - 24:00 arası değiştirebileceğimiz interaktif kontrol widget'ı.
class DayCycleTimeControlCard extends ConsumerWidget {
  const DayCycleTimeControlCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(dayCycleControllerProvider);
    final state = controller.state;
    final theme = state.currentTheme;

    final double totalMinutes =
        (state.activeTime.hour * 60 + state.activeTime.minute).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.ambientColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.textPrimary.withValues(alpha: 0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık ve Rozet
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      color: theme.textPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Zaman Simülatörü',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          shadows: kDayCycleTextShadows,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isSimulated)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.accentColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Simülasyon Aktif',
                    style: TextStyle(
                      color: _getContrastTextColor(theme.accentColor),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Durum Detayları
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildInfoColumn(
                    'Saat',
                    _formatTimeOfDay(state.activeTime),
                    theme,
                  ),
                ),
                Expanded(
                  child: _buildInfoColumn(
                    'Mevcut',
                    state.currentStage.label,
                    theme,
                  ),
                ),
                Expanded(
                  child: _buildInfoColumn(
                    'Sonraki',
                    state.nextStage.label,
                    theme,
                  ),
                ),
                Expanded(
                  child: _buildInfoColumn(
                    'Geçiş',
                    '%${(state.progress * 100).toInt()}',
                    theme,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Slider (00:00 - 24:00)
          Row(
            children: [
              Text(
                '00:00',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  shadows: kDayCycleTextShadows,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: theme.accentColor,
                    inactiveTrackColor: theme.textPrimary.withValues(alpha: 0.2),
                    thumbColor: theme.accentColor,
                    overlayColor: theme.accentColor.withValues(alpha: 0.2),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: totalMinutes,
                    max: 1440,
                    divisions: 288, // Her 5 dakikada bir çentik
                    onChanged: (value) {
                      final hour = (value / 60).floor() % 24;
                      final minute = (value % 60).floor();
                      ref.read(dayCycleControllerProvider).setSimulatedTime(
                            TimeOfDay(hour: hour, minute: minute),
                          );
                    },
                  ),
                ),
              ),
              Text(
                '24:00',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  shadows: kDayCycleTextShadows,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Butonlar (-1 Saat, +1 Saat, Cihaz Saati)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shiftTime(ref, state.activeTime, -1),
                  icon: const Icon(Icons.history_rounded, size: 15),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('-1 Saat'),
                  ),
                  style: _buttonStyle(theme),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shiftTime(ref, state.activeTime, 1),
                  icon: const Icon(Icons.update_rounded, size: 15),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('+1 Saat'),
                  ),
                  style: _buttonStyle(theme),
                ),
              ),
              if (state.isSimulated) ...[
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () {
                    ref.read(dayCycleControllerProvider).clearSimulatedTime();
                  },
                  icon: const Icon(Icons.restart_alt_rounded, size: 20),
                  color: theme.textPrimary,
                  tooltip: 'Cihaz Saatini Kullan',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: theme.textPrimary.withValues(alpha: 0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          // Zaman Dilimi Çipleri (9 Aşamaya Hızlı Atlama)
          Text(
            'Hızlı Zaman Dilimi Seçimi:',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              shadows: kDayCycleTextShadows,
            ),
          ),
          const SizedBox(height: 8),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: DayCycleStage.values.map((stage) {
                final isSelected = state.currentStage == stage;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(stage.label),
                    selected: isSelected,
                    selectedColor: theme.accentColor,
                    backgroundColor: theme.ambientColor.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? _getContrastTextColor(theme.accentColor)
                          : theme.textPrimary,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (_) {
                      final targetTime = _getStageSampleTime(stage);
                      ref
                          .read(dayCycleControllerProvider)
                          .setSimulatedTime(targetTime);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, DayCycleTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 11,
            shadows: kDayCycleTextShadows,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              shadows: kDayCycleTextShadows,
            ),
          ),
        ),
      ],
    );
  }

  ButtonStyle _buttonStyle(DayCycleTheme theme) {
    return OutlinedButton.styleFrom(
      foregroundColor: theme.textPrimary,
      side: BorderSide(color: theme.textPrimary.withValues(alpha: 0.3)),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    );
  }

  void _shiftTime(WidgetRef ref, TimeOfDay current, int hours) {
    final newHour = (current.hour + hours) % 24;
    final adjustedHour = newHour < 0 ? newHour + 24 : newHour;
    ref.read(dayCycleControllerProvider).setSimulatedTime(
          TimeOfDay(hour: adjustedHour, minute: current.minute),
        );
  }

  TimeOfDay _getStageSampleTime(DayCycleStage stage) {
    switch (stage) {
      case DayCycleStage.night:
        return const TimeOfDay(hour: 2, minute: 0);
      case DayCycleStage.dawn:
        return const TimeOfDay(hour: 5, minute: 15);
      case DayCycleStage.sunrise:
        return const TimeOfDay(hour: 6, minute: 45);
      case DayCycleStage.morning:
        return const TimeOfDay(hour: 9, minute: 30);
      case DayCycleStage.noon:
        return const TimeOfDay(hour: 13, minute: 30);
      case DayCycleStage.goldenHour:
        return const TimeOfDay(hour: 17, minute: 15);
      case DayCycleStage.sunset:
        return const TimeOfDay(hour: 19, minute: 0);
      case DayCycleStage.blueHour:
        return const TimeOfDay(hour: 20, minute: 20);
      case DayCycleStage.twilight:
        return const TimeOfDay(hour: 22, minute: 30);
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Color _getContrastTextColor(Color background) {
    final double brightness =
        (background.red * 299 + background.green * 587 + background.blue * 114) / 1000;
    return brightness > 128 ? Colors.black : Colors.white;
  }
}
