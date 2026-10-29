import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/isar_service.dart';
import '../settings/domain/models/settings_model.dart';
import '../database/sync_service.dart';

final StateNotifierProvider<FontNotifier, String> fontProvider = StateNotifierProvider<FontNotifier, String>((StateNotifierProviderRef<FontNotifier, String> ref) {
  return FontNotifier(ref);
});

class FontNotifier extends StateNotifier<String> {
  final Ref ref;
  FontNotifier(this.ref) : super('Plus Jakarta Sans') {
    _loadFont();
  }

  Future<void> _loadFont() async {
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel? settings = await isarService.getSettings();
    if (settings != null && settings.fontFamily.isNotEmpty) {
      if (availableFonts.contains(settings.fontFamily)) {
        state = settings.fontFamily;
      } else {
        state = 'Plus Jakarta Sans';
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
  'Plus Jakarta Sans',
  'JetBrains Mono',
  'Outfit',
  'Montserrat',
  'Poppins',
  'Inter',
  'Space Grotesk',
  'Lexend',
  'Raleway',
  'Lora',
];
