import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants.dart';
import '../database/isar_service.dart';
import '../settings/domain/models/settings_model.dart';

final Provider<AdManager> adManagerProvider = Provider<AdManager>((ProviderRef<AdManager> ref) => AdManager(ref));

class AdManager {
  final Ref ref;
  RewardedAd? _rewardedAd;
  bool _isAdLoading = false;
  
  static const Duration adCooldown = Duration(minutes: 30);

  AdManager(this.ref);

  Future<void> loadRewardedAd() async {
    if (_isAdLoading || _rewardedAd != null) return;
    
    _isAdLoading = true;
    await RewardedAd.load(
      adUnitId: MonetizationConstants.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _isAdLoading = false;
          debugPrint('Rewarded ad loaded');
        },
        onAdFailedToLoad: (LoadAdError error) {
          _rewardedAd = null;
          _isAdLoading = false;
          debugPrint('Rewarded ad failed to load: $error');
        },
      ),
    );
  }

  Future<bool> canWatchAd() async {
    final IsarService isar = ref.read(isarServiceProvider);
    final SettingsModel? settings = await isar.getSettings();
    if (settings == null || settings.lastAdWatch == null) return true;
    
    final DateTime nextAvailableTime = settings.lastAdWatch!.add(adCooldown);
    return DateTime.now().isAfter(nextAvailableTime);
  }

  Future<void> _updateLastAdWatch() async {
    final IsarService isar = ref.read(isarServiceProvider);
    final SettingsModel settings = await isar.getSettings() ?? SettingsModel();
    settings.lastAdWatch = DateTime.now();
    settings.lastModified = DateTime.now();
    await isar.saveSettings(settings);
  }

  Future<void> showRewardedAd({
    required Function(RewardItem reward) onUserEarnedReward,
    Function? onAdDismissed,
  }) async {
    if (!await canWatchAd()) {
      debugPrint('Ad is on cooldown');
      return;
    }

    if (_rewardedAd == null) {
      await loadRewardedAd();
      if (_rewardedAd == null) {
        debugPrint('Ad not ready');
        return;
      }
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
        if (onAdDismissed != null) onAdDismissed();
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
      },
    );

    await _rewardedAd!.show(onUserEarnedReward: (AdWithoutView ad, RewardItem reward) async {
      await _updateLastAdWatch();
      onUserEarnedReward(reward);
    });
  }
}
