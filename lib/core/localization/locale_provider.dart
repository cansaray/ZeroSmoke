import 'dart:async';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../l10n/app_localizations.dart';
import '../database/isar_service.dart';
import '../settings/domain/models/settings_model.dart';
import '../database/sync_service.dart';

class AppLanguage {
  final String code;
  final String name;
  final String nativeName;
  final String flag;
  final bool isRtl;

  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
    this.isRtl = false,
  });
}

const List<AppLanguage> supportedAppLanguages = <AppLanguage>[
  AppLanguage(code: 'tr', name: 'Turkish', nativeName: 'Türkçe', flag: '🇹🇷'),
  AppLanguage(code: 'en', name: 'English', nativeName: 'English', flag: '🇬🇧'),
  AppLanguage(code: 'de', name: 'German', nativeName: 'Deutsch', flag: '🇩🇪'),
  AppLanguage(code: 'fr', name: 'French', nativeName: 'Français', flag: '🇫🇷'),
  AppLanguage(code: 'es', name: 'Spanish', nativeName: 'Español', flag: '🇪🇸'),
  AppLanguage(code: 'it', name: 'Italian', nativeName: 'Italiano', flag: '🇮🇹'),
  AppLanguage(code: 'ru', name: 'Russian', nativeName: 'Русский', flag: '🇷🇺'),
  AppLanguage(code: 'ja', name: 'Japanese', nativeName: '日本語', flag: '🇯🇵'),
];

final StateNotifierProvider<LocaleNotifier, Locale> localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((StateNotifierProviderRef<LocaleNotifier, Locale> ref) {
  return LocaleNotifier(ref);
});

final Provider<bool> isRtlProvider = Provider<bool>((ProviderRef<bool> ref) {
  return false;
});

final Provider<AppLanguage> currentLanguageProvider = Provider<AppLanguage>((ProviderRef<AppLanguage> ref) {
  final Locale currentLocale = ref.watch(localeProvider);
  return supportedAppLanguages.firstWhere(
    (AppLanguage lang) => lang.code == currentLocale.languageCode,
    orElse: () => supportedAppLanguages.firstWhere((AppLanguage lang) => lang.code == 'en'),
  );
});

class LocaleNotifier extends StateNotifier<Locale> {
  final Ref ref;

  LocaleNotifier(this.ref) : super(_getInitialLocale()) {
    _loadLocale();
  }

  static Locale _getInitialLocale() {
    final Locale systemLocale = PlatformDispatcher.instance.locale;
    final List<String> supportedCodes =
        AppLocalizations.supportedLocales.map((Locale l) => l.languageCode).toList();

    if (supportedCodes.contains(systemLocale.languageCode)) {
      return Locale(systemLocale.languageCode);
    }
    return const Locale('en');
  }

  Future<void> _loadLocale() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedLang = prefs.getString('selected_language_code');

    String targetLang = 'tr';
    if (savedLang != null && savedLang.isNotEmpty && savedLang != 'ar') {
      targetLang = savedLang;
    } else {
      final IsarService isarService = ref.read(isarServiceProvider);
      final SettingsModel? settings = await isarService.getSettings();
      if (settings != null && settings.languageCode.isNotEmpty && settings.languageCode != 'ar') {
        targetLang = settings.languageCode;
      }
    }

    try {
      await initializeDateFormatting(targetLang);
    } catch (_) {}

    state = Locale(targetLang);
    Intl.defaultLocale = targetLang;
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode == 'ar') return;
    
    try {
      await initializeDateFormatting(locale.languageCode);
    } catch (_) {}

    state = locale;
    Intl.defaultLocale = locale.languageCode;

    // Save to SharedPreferences
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language_code', locale.languageCode);

    // Save to Isar Database
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel settings = await isarService.getSettings() ?? SettingsModel();
    settings.languageCode = locale.languageCode;
    settings.lastModified = DateTime.now();
    await isarService.saveSettings(settings);

    unawaited(ref.read(syncServiceProvider).syncAll());
  }

  Future<void> setLanguageCode(String code) async {
    await setLocale(Locale(code));
  }
}
