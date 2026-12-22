class AppAssets {
  static const String cdnBaseUrl = String.fromEnvironment(
    'CDN_BASE_URL',
    defaultValue: 'https://pub-f86ab16df9e34447a917abb80746e4b9.r2.dev',
  );

  static String getThemeUrl(String themeId) {
    return '$cdnBaseUrl/themes/$themeId.zip';
  }
}

class MonetizationConstants {
  /// Override in release builds via:
  /// `--dart-define=ADMOB_REWARDED_AD_UNIT_ID=ca-app-pub-xxx/yyy`
  static const String rewardedAdUnitId = String.fromEnvironment(
    'ADMOB_REWARDED_AD_UNIT_ID',
    defaultValue: 'ca-app-pub-3940256099942544/5224354917',
  );

  /// Override in release builds via:
  /// `--dart-define=REVENUECAT_APPLE_KEY=appl_xxx`
  /// `--dart-define=REVENUECAT_GOOGLE_KEY=goog_xxx`
  static const String revenueCatAppleKey = String.fromEnvironment(
    'REVENUECAT_APPLE_KEY',
    defaultValue: 'appl_placeholder',
  );
  static const String revenueCatGoogleKey = String.fromEnvironment(
    'REVENUECAT_GOOGLE_KEY',
    defaultValue: 'goog_placeholder',
  );

  static const String premiumEntitlementId = 'premium';
}
