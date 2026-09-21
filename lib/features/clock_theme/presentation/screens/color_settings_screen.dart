import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/theme_color_controller.dart';
import '../widgets/painters/breathing_pulse_painter.dart';

class ColorSettingsScreen extends ConsumerStatefulWidget {
  const ColorSettingsScreen({super.key});

  @override
  ConsumerState<ColorSettingsScreen> createState() => _ColorSettingsScreenState();
}

class _ColorSettingsScreenState extends ConsumerState<ColorSettingsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _previewController;

  @override
  void initState() {
    super.initState();
    _previewController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _previewController.dispose();
    super.dispose();
  }

  void _openColorPicker(
    BuildContext context, 
    String title, 
    Color initialColor, 
    ValueChanged<Color> onColorChanged,
    VoidCallback onSave,
  ) {
    Color tempColor = initialColor;
    final Color originalColor = initialColor; // İptal edilirse geri dönülecek ilk renk

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title, style: const TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF222222),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: initialColor,
              onColorChanged: (color) {
                tempColor = color;
                onColorChanged(color); 
              },
              pickerAreaHeightPercent: 0.8,
              displayThumbColor: true,
              paletteType: PaletteType.hsvWithHue,
              labelTypes: const [],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('İPTAL', style: TextStyle(color: Colors.grey)),
              onPressed: () {
                onColorChanged(originalColor);
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
              child: const Text('KAYDET', style: TextStyle(color: Colors.white)),
              onPressed: () {
                onColorChanged(tempColor);
                onSave(); 
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 💡 ÖNERİ 2 (Bölüm A): Tüm nesneyi izlemek yerine sadece arka plan rengini izliyoruz.
    // Diğer renkler değiştiğinde Scaffold (ve tüm sayfa) boş yere baştan çizilmeyecek.
    final bgColor = ref.watch(themeColorProvider.select((state) => state.backgroundColor));

    return Scaffold(
      backgroundColor: bgColor, 
      appBar: AppBar(
        title: const Text('Renk Yönetimi'),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Varsayılana Dön',
            onPressed: () => ref.read(themeColorProvider).resetToDefaults(),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Center(
              // Önizleme ekranı tüm renklere ihtiyaç duyduğu için kendi içinde Consumer ile sarmaladık.
              child: Consumer(
                builder: (context, ref, child) {
                  final themeColors = ref.watch(themeColorProvider);
                  
                  return AnimatedBuilder(
                    animation: _previewController,
                    builder: (context, child) {
                      final secondsProgress = _previewController.value;
                      final minutesProgress = (_previewController.value / 60) + 0.25; 
                      
                      // 💡 ÖNERİ 1: RepaintBoundary ile CustomPaint izole edildi.
                      // Saniyede 60 kez çalışan bu alan artık ekranın geri kalanını yormayacak!
                      return RepaintBoundary(
                        child: CustomPaint(
                          size: const Size(250, 250),
                          painter: BreathingPulsePainter(
                            pulseValue: (math.sin(secondsProgress * math.pi * 2) + 1) / 2,
                            secondsProgress: secondsProgress,
                            minutesProgress: minutesProgress,
                            hoursProgress: 0.5,
                            clockLineColor: themeColors.clockLineColor,
                            secondTailColor: themeColors.secondTailColor,
                            minuteArrowColor: themeColors.minuteArrowColor,
                            innerTextColor: themeColors.innerTextColor,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildColorTile(
                    title: 'Arka Plan',
                    pickerTitle: 'Arka Plan Rengi',
                    colorSelector: (state) => state.backgroundColor,
                    onUpdate: (controller, color, save) => controller.updateColor(background: color, saveToStorage: save),
                  ),
                  _buildColorTile(
                    title: 'Saat Çizgisi (Dış Ark)',
                    pickerTitle: 'Saat Çizgisi Rengi',
                    colorSelector: (state) => state.clockLineColor,
                    onUpdate: (controller, color, save) => controller.updateColor(clockLine: color, saveToStorage: save),
                  ),
                  _buildColorTile(
                    title: 'Saniye Kuyruğu (Neon)',
                    pickerTitle: 'Saniye Kuyruğu Rengi',
                    colorSelector: (state) => state.secondTailColor,
                    onUpdate: (controller, color, save) => controller.updateColor(secondTail: color, saveToStorage: save),
                  ),
                  _buildColorTile(
                    title: 'Dakika Oku (Cam İmleç)',
                    pickerTitle: 'Dakika Oku Rengi',
                    colorSelector: (state) => state.minuteArrowColor,
                    onUpdate: (controller, color, save) => controller.updateColor(minuteArrow: color, saveToStorage: save),
                  ),
                  _buildColorTile(
                    title: 'İç Metinler (Sayılar)',
                    pickerTitle: 'İç Metin Rengi',
                    colorSelector: (state) => state.innerTextColor,
                    onUpdate: (controller, color, save) => controller.updateColor(innerText: color, saveToStorage: save),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 16),
                  Consumer(
                    builder: (context, ref, child) {
                      final is24H = ref.watch(themeColorProvider.select((state) => state.is24HourFormat));
                      return SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        title: const Text('24 Saat Formatı', style: TextStyle(color: Colors.white, fontSize: 16)),
                        subtitle: Text(
                          is24H ? 'Şu an: 00-23 arası gösteriliyor' : 'Şu an: 01-12 arası gösteriliyor',
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        value: is24H,
                        activeColor: Colors.blueAccent,
                        onChanged: (bool value) {
                          ref.read(themeColorProvider).toggle24HourFormat(value);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 💡 ÖNERİ 2 (Bölüm B): Her bir renk kutucuğu sadece kendi rengini dinliyor (Consumer & select).
  Widget _buildColorTile({
    required String title,
    required String pickerTitle,
    required Color Function(ThemeColorController) colorSelector,
    required void Function(ThemeColorController, Color, bool) onUpdate,
  }) {
    return Consumer(
      builder: (context, ref, child) {
        // Sadece ilgili renk güncellendiğinde bu ListTile yeniden çizilir
        final currentColor = ref.watch(themeColorProvider.select(colorSelector));
        
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
          trailing: GestureDetector(
            onTap: () {
              final controller = ref.read(themeColorProvider);
              _openColorPicker(
                context,
                pickerTitle,
                currentColor,
                (color) => onUpdate(controller, color, false),
                () => onUpdate(controller, currentColor, true), // Kaydet butonu
              );
            },
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: currentColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white38, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: currentColor.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          onTap: () {
            final controller = ref.read(themeColorProvider);
            _openColorPicker(
              context,
              pickerTitle,
              currentColor,
              (color) => onUpdate(controller, color, false),
              () => onUpdate(controller, currentColor, true),
            );
          },
        );
      },
    );
  }
}
