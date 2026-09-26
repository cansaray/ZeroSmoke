import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum HeroTimerStyle {
  eclipse,
  linearProgress,
  minimalistTypographic
}

extension HeroTimerStyleExtension on HeroTimerStyle {
  String get displayName {
    switch (this) {
      case HeroTimerStyle.eclipse:
        return 'Güneş Tutulması (Eclipse)';
      case HeroTimerStyle.linearProgress:
        return 'İnce Lineer Şerit';
      case HeroTimerStyle.minimalistTypographic:
        return 'Minimalist Ambient';
    }
  }
}

final heroTimerStyleProvider =
    StateNotifierProvider<HeroTimerStyleNotifier, HeroTimerStyle>((ref) {
  return HeroTimerStyleNotifier();
});

class HeroTimerStyleNotifier extends StateNotifier<HeroTimerStyle> {
  HeroTimerStyleNotifier() : super(HeroTimerStyle.eclipse) {
    _load();
  }

  static const _key = 'hero_timer_style_preference_v1';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_key);
    if (index != null && index >= 0 && index < HeroTimerStyle.values.length) {
      state = HeroTimerStyle.values[index];
    }
  }

  Future<void> setStyle(HeroTimerStyle style) async {
    state = style;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, style.index);
  }
}
