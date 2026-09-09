import 'dart:async';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../l10n/app_localizations.dart';
import '../database/isar_service.dart';
import '../settings/domain/models/settings_model.dart';
import '../database/sync_service.dart';

final StateNotifierProvider<LocaleNotifier, Locale> localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((StateNotifierProviderRef<LocaleNotifier, Locale> ref) {
  return LocaleNotifier(ref);
});

class LocaleNotifier extends StateNotifier<Locale> {
  final Ref ref;

  LocaleNotifier(this.ref) : super(_getInitialLocale()) {
    _loadLocale();
  }

  static Locale _getInitialLocale() {
    final Locale systemLocale = PlatformDispatcher.instance.locale;
    final List<String> supportedCodes = AppLocalizations.supportedLocales.map((Locale l) => l.languageCode).toList();

    if (supportedCodes.contains(systemLocale.languageCode)) {
      return Locale(systemLocale.languageCode);
    }
    return const Locale('en');
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedLang = prefs.getString('selected_language_code');

    if (savedLang != null && savedLang.isNotEmpty) {
      state = Locale(savedLang);
    } else {
      final IsarService isarService = ref.read(isarServiceProvider);
      final SettingsModel? settings = await isarService.getSettings();
      if (settings != null && settings.languageCode.isNotEmpty) {
        state = Locale(settings.languageCode);
      }
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    
    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language_code', locale.languageCode);

    // Save to Isar Database
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel settings = await isarService.getSettings() ?? SettingsModel();
    settings.languageCode = locale.languageCode;
    settings.lastModified = DateTime.now();
    await isarService.saveSettings(settings);
    
    unawaited(ref.read(syncServiceProvider).syncAll());
  }
}
