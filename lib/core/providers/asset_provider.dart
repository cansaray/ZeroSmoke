import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/asset_service.dart';

final StateNotifierProvider<ThemeDownloadNotifier, Map<String, double>> themeDownloadProvider = StateNotifierProvider<ThemeDownloadNotifier, Map<String, double>>((StateNotifierProviderRef<ThemeDownloadNotifier, Map<String, double>> ref) {
  return ThemeDownloadNotifier(ref.read(assetServiceProvider));
});

class ThemeDownloadNotifier extends StateNotifier<Map<String, double>> {
  final AssetService _assetService;

  ThemeDownloadNotifier(this._assetService) : super(<String, double>{});

  Future<void> downloadTheme(String themeId, String url) async {
    if (state.containsKey(themeId) && state[themeId] == 1.0) return;
    
    // Check if already downloaded on disk
    final bool isDownloaded = await _assetService.isThemeDownloaded(themeId);
    if (isDownloaded) {
      state = <String, double>{...state, themeId: 1.0};
      return;
    }

    try {
      state = <String, double>{...state, themeId: 0.0};
      await _assetService.downloadAndExtractTheme(
        themeId, 
        url,
        onProgress: (double progress) {
          state = <String, double>{...state, themeId: progress};
        },
      );
      state = <String, double>{...state, themeId: 1.0};
    } catch (e) {
      state = <String, double>{...state, themeId: -1.0}; // Error state
      rethrow;
    }
  }

  Future<List<String>> getFrames(String themeId) async {
    return await _assetService.getThemeFrames(themeId);
  }
}

final FutureProviderFamily<List<String>, String> themeFramesProvider = FutureProvider.family<List<String>, String>((FutureProviderRef<List<String>> ref, String themeId) async {
  final AssetService assetService = ref.read(assetServiceProvider);
  return await assetService.getThemeFrames(themeId);
});
