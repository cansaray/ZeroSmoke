class AppAssets {
  static const String cdnBaseUrl = 'https://pub-f86ab16df9e34447a917abb80746e4b9.r2.dev';
  
  static String getThemeUrl(String themeId) {
    // Specifically handling the cherry_tree theme name provided by user
    if (themeId == 'cherry_tree') {
      return '$cdnBaseUrl/themes/cherry_tree_60frames.zip';
    }
    return '$cdnBaseUrl/themes/$themeId.zip';
  }
}

class MonetizationConstants {
  // Test unit IDs
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  
  // RevenueCat API Keys (Placeholders)
  static const String revenueCatAppleKey = 'goog_placeholder';
  static const String revenueCatGoogleKey = 'goog_placeholder';
  
  static const String premiumEntitlementId = 'premium';
}
