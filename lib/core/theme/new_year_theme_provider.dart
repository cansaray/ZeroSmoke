import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/new_year_2027_service.dart';

/// Reactive provider for the user's New Year Midnight Gold theme preference:
/// - 'auto' (default): active automatically Dec 31 – Jan 2
/// - 'midnight_gold': user chose to keep the festive Midnight Gold theme permanently
/// - 'classic': user prefers classic dynamic duration colors
class NewYearThemeModeNotifier extends Notifier<String> {
  @override
  String build() {
    _hydrate();
    return NewYear2027Service.themeMode;
  }

  Future<void> _hydrate() async {
    final String saved = await NewYear2027Service.initThemeMode();
    if (state != saved) {
      state = saved;
    }
  }

  Future<void> setMode(String mode) async {
    await NewYear2027Service.setThemeMode(mode);
    state = mode;
  }
}

final NotifierProvider<NewYearThemeModeNotifier, String> newYearThemeModeProvider =
    NotifierProvider<NewYearThemeModeNotifier, String>(NewYearThemeModeNotifier.new);
