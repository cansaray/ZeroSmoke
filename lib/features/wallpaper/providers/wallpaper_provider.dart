import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/core/models/quote.dart';
import '../services/wallpaper_generator_service.dart';
import '../../../../core/services/quote_service.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../settings/presentation/providers/wallpaper_settings_provider.dart';
import '../../dashboard/presentation/providers/stats_provider.dart';

/// Provider for the WallpaperGeneratorService.
final Provider<WallpaperGeneratorService> wallpaperGeneratorServiceProvider = Provider<WallpaperGeneratorService>((ProviderRef<WallpaperGeneratorService> ref) {
  return WallpaperGeneratorService();
});

/// State for the wallpaper preview.
class WallpaperPreviewState {
  final Uint8List? bytes;
  final String? quote;
  final bool isGenerating;
  final int selectedTemplateIndex;

  WallpaperPreviewState({
    this.bytes,
    this.quote,
    this.isGenerating = false,
    this.selectedTemplateIndex = 2, // Default to Industrial (Day 0)
  });

  WallpaperPreviewState copyWith({
    Uint8List? bytes,
    String? quote,
    bool? isGenerating,
    int? selectedTemplateIndex,
  }) {
    return WallpaperPreviewState(
      bytes: bytes ?? this.bytes,
      quote: quote ?? this.quote,
      isGenerating: isGenerating ?? this.isGenerating,
      selectedTemplateIndex: selectedTemplateIndex ?? this.selectedTemplateIndex,
    );
  }
}

/// Notifier to manage the wallpaper preview state.
class WallpaperPreviewNotifier extends StateNotifier<WallpaperPreviewState> {
  final Ref ref;

  WallpaperPreviewNotifier(this.ref) : super(WallpaperPreviewState(
    selectedTemplateIndex: ref.read(wallpaperSettingsProvider).selectedTemplateIndex,
  ));

  Future<void> generateNew() async {
    if (state.isGenerating) return;

    state = state.copyWith(isGenerating: true);

    try {
      final bool isCrisis = ref.read(isCrisisDayProvider);
      final QuoteService quoteService = ref.read(quoteServiceProvider);
      final Quote? quote = await quoteService.getRandomQuote(isCrisis: isCrisis);
      
      final AppThemeModel themeModel = isCrisis 
          ? AppTheme.themes['crisis']! 
          : ref.read(themeProvider).currentTheme;
          
      final WallpaperGeneratorService engine = ref.read(wallpaperGeneratorServiceProvider);

      if (quote != null) {
        final Uint8List bytes = await engine.generateWallpaperBytes(
          quote: quote.text,
          theme: themeModel,
          templateIndex: state.selectedTemplateIndex,
        );
        state = state.copyWith(
          bytes: bytes,
          quote: quote.text,
          isGenerating: false,
        );
      } else {
        state = state.copyWith(isGenerating: false);
      }
    } catch (e) {
      state = state.copyWith(isGenerating: false);
      rethrow;
    }
  }

  void setPreview(Uint8List bytes, String quote) {
    state = state.copyWith(bytes: bytes, quote: quote);
  }

  void selectTemplate(int index) {
    if (state.selectedTemplateIndex == index) return;
    state = state.copyWith(selectedTemplateIndex: index);
    ref.read(wallpaperSettingsProvider.notifier).setSelectedTemplateIndex(index);
    generateNew();
  }
}

/// Provider for the wallpaper preview state.
final StateNotifierProvider<WallpaperPreviewNotifier, WallpaperPreviewState> wallpaperPreviewProvider = StateNotifierProvider<WallpaperPreviewNotifier, WallpaperPreviewState>((StateNotifierProviderRef<WallpaperPreviewNotifier, WallpaperPreviewState> ref) {
  return WallpaperPreviewNotifier(ref);
});
