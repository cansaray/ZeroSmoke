import 'dart:async';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel? settings = await isarService.getSettings();
    if (settings != null && settings.languageCode.isNotEmpty && settings.languageCode != 'en') {
      state = Locale(settings.languageCode);
    } else if (settings != null && settings.languageCode == 'en') {
       // Eğer 'en' ise ama sistem dili desteklenen başka bir dilse (örneğin tr), 
       // ve kullanıcı henüz manuel seçim yapmadıysa sistem dilini tercih etmeliyiz.
       // Ancak şu anki yapıda 'en' hem varsayılan hem de seçilmiş dil olabilir.
       // Bu yüzden şimdilik sadece boş değilse set ediyoruz.
       state = Locale(settings.languageCode);
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel settings = await isarService.getSettings() ?? SettingsModel();
    settings.languageCode = locale.languageCode;
    settings.lastModified = DateTime.now();
    await isarService.saveSettings(settings);
    unawaited(ref.read(syncServiceProvider).syncAll());
  }
}
