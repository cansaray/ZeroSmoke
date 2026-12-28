import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Zero-dependency stub: Nefes+ is permanently 100% ad-free for everyone.
final Provider<AdManager> adManagerProvider = Provider<AdManager>((Ref ref) => AdManager(ref));

class AdManager {
  final Ref ref;

  AdManager(this.ref);

  Future<void> loadRewardedAd() async {}

  Future<bool> canWatchAd() async => true;

  Future<void> showRewardedAd({
    required void Function() onUserEarnedReward,
    void Function()? onAdDismissed,
  }) async {
    onUserEarnedReward();
    onAdDismissed?.call();
  }
}
