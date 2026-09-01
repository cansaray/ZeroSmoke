import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/isar_service.dart';
import '../settings/domain/models/settings_model.dart';
import '../database/sync_service.dart';

final StateNotifierProvider<FontNotifier, String> fontProvider = StateNotifierProvider<FontNotifier, String>((StateNotifierProviderRef<FontNotifier, String> ref) {
  return FontNotifier(ref);
});

class FontNotifier extends StateNotifier<String> {
  final Ref ref;
  FontNotifier(this.ref) : super('Poppins') {
    _loadFont();
  }

  Future<void> _loadFont() async {
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel? settings = await isarService.getSettings();
    if (settings != null && settings.fontFamily.isNotEmpty) {
      // Geçerli font listesinde mi kontrol et, değilse varsayılana dön
      if (availableFonts.contains(settings.fontFamily)) {
        state = settings.fontFamily;
      } else {
        state = 'Poppins';
      }
    }
  }

  Future<void> setFont(String fontFamily) async {
    state = fontFamily;
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel settings = await isarService.getSettings() ?? SettingsModel();
    settings.fontFamily = fontFamily;
    settings.lastModified = DateTime.now();
    await isarService.saveSettings(settings);
    ref.read(syncServiceProvider).syncAll();
  }
}

final List<String> availableFonts = <String>[
  'Poppins',
  'Roboto',
  'Open Sans',
  'Lato',
  'Montserrat',
  'Ubuntu',
  'Raleway',
];
