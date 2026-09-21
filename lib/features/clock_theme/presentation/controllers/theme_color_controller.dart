import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Riverpod Provider Tanımlaması (Uygulamanın her yerinden erişebilmek için)
final themeColorProvider = ChangeNotifierProvider<ThemeColorController>((ref) {
  return ThemeColorController();
});

class ThemeColorController extends ChangeNotifier {
  // Varsayılan Renkler
  static const Color defaultBackground = Color(0xFF121212);
  static const Color defaultInnerText = Colors.white;
  static const Color defaultClockLine = Color(0xFF9D4EDD); // Quantum Purple
  static const Color defaultSecondTail = Color(0xFF00F5D4); // Soft Aqua
  static const Color defaultMinuteArrow = Colors.white;

  Color _backgroundColor = defaultBackground;
  Color _innerTextColor = defaultInnerText;
  Color _clockLineColor = defaultClockLine;
  Color _secondTailColor = defaultSecondTail;
  Color _minuteArrowColor = defaultMinuteArrow;

  bool _is24HourFormat = true; // 24H or 12H format

  // Getterlar
  Color get backgroundColor => _backgroundColor;
  Color get innerTextColor => _innerTextColor;
  Color get clockLineColor => _clockLineColor;
  Color get secondTailColor => _secondTailColor;
  Color get minuteArrowColor => _minuteArrowColor;
  bool get is24HourFormat => _is24HourFormat;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  ThemeColorController() {
    _loadColors();
  }

  // Renkleri SharedPreferences'tan Yükleme
  Future<void> _loadColors() async {
    final prefs = await SharedPreferences.getInstance();
    
    _backgroundColor = _colorFromInt(prefs.getInt('color_background')) ?? defaultBackground;
    _innerTextColor = _colorFromInt(prefs.getInt('color_innerText')) ?? defaultInnerText;
    _clockLineColor = _colorFromInt(prefs.getInt('color_clockLine')) ?? defaultClockLine;
    _secondTailColor = _colorFromInt(prefs.getInt('color_secondTail')) ?? defaultSecondTail;
    _minuteArrowColor = _colorFromInt(prefs.getInt('color_minuteArrow')) ?? defaultMinuteArrow;
    _is24HourFormat = prefs.getBool('is_24_hour_format') ?? true;

    _isInitialized = true;
    notifyListeners();
  }

  // Özel Renk Güncelleme (Geçici Önizleme veya Kalıcı Kayıt için)
  Future<void> updateColor({
    Color? background,
    Color? innerText,
    Color? clockLine,
    Color? secondTail,
    Color? minuteArrow,
    bool saveToStorage = true,
  }) async {
    if (background != null) _backgroundColor = background;
    if (innerText != null) _innerTextColor = innerText;
    if (clockLine != null) _clockLineColor = clockLine;
    if (secondTail != null) _secondTailColor = secondTail;
    if (minuteArrow != null) _minuteArrowColor = minuteArrow;

    notifyListeners();

    if (saveToStorage) {
      await _saveColors();
    }
  }
  
  // Varsayılanlara Dön
  Future<void> resetToDefaults() async {
    _backgroundColor = defaultBackground;
    _innerTextColor = defaultInnerText;
    _clockLineColor = defaultClockLine;
    _secondTailColor = defaultSecondTail;
    _minuteArrowColor = defaultMinuteArrow;
    
    notifyListeners();
    await _saveColors();
  }

  // Tüm renkleri diske kaydetme
  Future<void> _saveColors() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('color_background', _backgroundColor.value);
    await prefs.setInt('color_innerText', _innerTextColor.value);
    await prefs.setInt('color_clockLine', _clockLineColor.value);
    await prefs.setInt('color_secondTail', _secondTailColor.value);
    await prefs.setInt('color_minuteArrow', _minuteArrowColor.value);
    await prefs.setBool('is_24_hour_format', _is24HourFormat);
  }

  // Saat formatını (12H / 24H) değiştirme
  Future<void> toggle24HourFormat(bool is24H) async {
    _is24HourFormat = is24H;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_24_hour_format', _is24HourFormat);
  }

  // Yardımcı Metot: int'ten Color çıkarma
  Color? _colorFromInt(int? value) {
    if (value == null) return null;
    return Color(value);
  }
}
