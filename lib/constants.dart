class AppAssets {
  static const String cdnBaseUrl = String.fromEnvironment(
    'CDN_BASE_URL',
    defaultValue: 'https://pub-f86ab16df9e34447a917abb80746e4b9.r2.dev',
  );

  static String getThemeUrl(String themeId) {
    return '$cdnBaseUrl/themes/$themeId.zip';
  }
}

/// Configuration for the New Year 2027 Gift Edition (friends & family release).
class GiftEditionConfig {
  /// Disables ads & paywalls and unlocks all features as a New Year gift.
  /// Pass `--dart-define=GIFT_EDITION=false` for commercial Play/App Store releases.
  static const bool isGiftEdition = bool.fromEnvironment(
    'GIFT_EDITION',
    defaultValue: true,
  );

  /// When true, forces the Dec 31 08:00 – Jan 2 00:00 New Year 2027 theme & intro
  /// immediately for preview/testing. Defaults to false so real calendar gating
  /// activates automatically on Dec 31 at 08:00.
  static const bool forceNewYearPreview = bool.fromEnvironment(
    'NEW_YEAR_PREVIEW',
    defaultValue: false,
  );

  static const String senderName = 'Kadir';
  static const double defaultPackPriceTry = 130.0;
}
