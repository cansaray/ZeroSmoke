import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('tr'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ZeroSmoke'**
  String get appTitle;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'A New Beginning'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We are here for a stronger \'you\' with every breath on this journey to freedom. Take your first step into a healthy, long life filled with your limitless potential.'**
  String get onboardingSubtitle;

  /// No description provided for @quitDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Quit Date'**
  String get quitDateLabel;

  /// No description provided for @dailyConsumptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Usage'**
  String get dailyConsumptionLabel;

  /// No description provided for @packSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pack Size'**
  String get packSizeLabel;

  /// No description provided for @packPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Pack Price'**
  String get packPriceLabel;

  /// No description provided for @minutesPerCigaretteLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration per Cigarette'**
  String get minutesPerCigaretteLabel;

  /// No description provided for @startJourneyButton.
  ///
  /// In en, this message translates to:
  /// **'Start the Journey'**
  String get startJourneyButton;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'General Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @fontLabel.
  ///
  /// In en, this message translates to:
  /// **'Font Family'**
  String get fontLabel;

  /// No description provided for @navPanel.
  ///
  /// In en, this message translates to:
  /// **'PANEL'**
  String get navPanel;

  /// No description provided for @navHealth.
  ///
  /// In en, this message translates to:
  /// **'HEALTH'**
  String get navHealth;

  /// No description provided for @onboardingQuitDateHint.
  ///
  /// In en, this message translates to:
  /// **'When exactly did you embark on this meaningful journey?'**
  String get onboardingQuitDateHint;

  /// No description provided for @onboardingConsumptionHint.
  ///
  /// In en, this message translates to:
  /// **'How many cigarettes did you average per day?'**
  String get onboardingConsumptionHint;

  /// No description provided for @onboardingPackSizeHint.
  ///
  /// In en, this message translates to:
  /// **'How many cigarettes are in the pack?'**
  String get onboardingPackSizeHint;

  /// No description provided for @onboardingYearsHint.
  ///
  /// In en, this message translates to:
  /// **'How many years have you been smoking?'**
  String get onboardingYearsHint;

  /// No description provided for @onboardingPriceHint.
  ///
  /// In en, this message translates to:
  /// **'What is the current price of a pack?'**
  String get onboardingPriceHint;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'STATISTICS'**
  String get navStats;

  /// No description provided for @navAchievements.
  ///
  /// In en, this message translates to:
  /// **'ACHIEVEMENTS'**
  String get navAchievements;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get navSettings;

  /// No description provided for @tourTitle.
  ///
  /// In en, this message translates to:
  /// **'INTERACTIVE TOUR'**
  String get tourTitle;

  /// No description provided for @tourSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shall we take a quick tour to explore the app?'**
  String get tourSubtitle;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'START TOUR'**
  String get tourStart;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get tourSkip;

  /// No description provided for @onboardingSectionStrategy.
  ///
  /// In en, this message translates to:
  /// **'STRATEGY'**
  String get onboardingSectionStrategy;

  /// No description provided for @onboardingSectionMetrics.
  ///
  /// In en, this message translates to:
  /// **'CONSUMPTION METRICS'**
  String get onboardingSectionMetrics;

  /// No description provided for @onboardingSectionEconomics.
  ///
  /// In en, this message translates to:
  /// **'ECONOMICS'**
  String get onboardingSectionEconomics;

  /// No description provided for @onboardingSectionReward.
  ///
  /// In en, this message translates to:
  /// **'REWARD SYSTEM (DREAM CHEST)'**
  String get onboardingSectionReward;

  /// No description provided for @yearsSmokedLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration of Addiction (Years)'**
  String get yearsSmokedLabel;

  /// No description provided for @dreamGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Goal (e.g. iPhone 16)'**
  String get dreamGoalLabel;

  /// No description provided for @dreamCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Price (\$)'**
  String get dreamCostLabel;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @dashboardTotalVolume.
  ///
  /// In en, this message translates to:
  /// **'TOTAL VOLUME: {days} DAYS'**
  String dashboardTotalVolume(String days);

  /// No description provided for @dashboardBiologicalRecovery.
  ///
  /// In en, this message translates to:
  /// **'BIOLOGICAL RECOVERY'**
  String get dashboardBiologicalRecovery;

  /// No description provided for @showcaseSettings.
  ///
  /// In en, this message translates to:
  /// **'Manage application settings from here.'**
  String get showcaseSettings;

  /// No description provided for @showcaseStreak.
  ///
  /// In en, this message translates to:
  /// **'Track your smoke-free time instantly.'**
  String get showcaseStreak;

  /// No description provided for @showcaseUrge.
  ///
  /// In en, this message translates to:
  /// **'Press this button for support when you have an urge to smoke.'**
  String get showcaseUrge;

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'STREAK DURATION'**
  String get streakTitle;

  /// No description provided for @yearUnit.
  ///
  /// In en, this message translates to:
  /// **'YEAR'**
  String get yearUnit;

  /// No description provided for @monthUnit.
  ///
  /// In en, this message translates to:
  /// **'MONTH'**
  String get monthUnit;

  /// No description provided for @weekUnit.
  ///
  /// In en, this message translates to:
  /// **'WK'**
  String get weekUnit;

  /// No description provided for @dayUnit.
  ///
  /// In en, this message translates to:
  /// **'DAY'**
  String get dayUnit;

  /// No description provided for @hourShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hourShort;

  /// No description provided for @minuteShort.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minuteShort;

  /// No description provided for @secondShort.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get secondShort;

  /// No description provided for @deficitTitle.
  ///
  /// In en, this message translates to:
  /// **'HISTORICAL BALANCE'**
  String get deficitTitle;

  /// No description provided for @burntMoney.
  ///
  /// In en, this message translates to:
  /// **'BURNT MONEY'**
  String get burntMoney;

  /// No description provided for @savingsTitle.
  ///
  /// In en, this message translates to:
  /// **'FINANCIAL GAIN'**
  String get savingsTitle;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorPrefix;

  /// No description provided for @dreamGoalDefault.
  ///
  /// In en, this message translates to:
  /// **'Apple Watch'**
  String get dreamGoalDefault;

  /// No description provided for @errorSavingData.
  ///
  /// In en, this message translates to:
  /// **'Error saving data: {error}'**
  String errorSavingData(String error);

  /// No description provided for @healthBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get healthBloodPressure;

  /// No description provided for @healthOxygenLevel.
  ///
  /// In en, this message translates to:
  /// **'Oxygen Level'**
  String get healthOxygenLevel;

  /// No description provided for @healthTasteSmell.
  ///
  /// In en, this message translates to:
  /// **'Taste & Smell'**
  String get healthTasteSmell;

  /// No description provided for @healthLungCapacity.
  ///
  /// In en, this message translates to:
  /// **'Lung Capacity'**
  String get healthLungCapacity;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Days'**
  String daysCount(String count);

  /// No description provided for @achievement_title_first_day.
  ///
  /// In en, this message translates to:
  /// **'First Step'**
  String get achievement_title_first_day;

  /// No description provided for @achievement_desc_first_day.
  ///
  /// In en, this message translates to:
  /// **'First 24 hours without smoking!'**
  String get achievement_desc_first_day;

  /// No description provided for @achievement_title_three_days.
  ///
  /// In en, this message translates to:
  /// **'Determined'**
  String get achievement_title_three_days;

  /// No description provided for @achievement_desc_three_days.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been clean for 3 days. Your body is getting used to oxygen.'**
  String get achievement_desc_three_days;

  /// No description provided for @achievement_title_one_week.
  ///
  /// In en, this message translates to:
  /// **'Sprouting'**
  String get achievement_title_one_week;

  /// No description provided for @achievement_desc_one_week.
  ///
  /// In en, this message translates to:
  /// **'A full week! Your willpower is starting to take root.'**
  String get achievement_desc_one_week;

  /// No description provided for @achievement_title_one_month.
  ///
  /// In en, this message translates to:
  /// **'Iron Will'**
  String get achievement_title_one_month;

  /// No description provided for @achievement_desc_one_month.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t smoked for a month. Your mental strength is impressive.'**
  String get achievement_desc_one_month;

  /// No description provided for @achievement_title_two_months.
  ///
  /// In en, this message translates to:
  /// **'Freedom of Breath'**
  String get achievement_title_two_months;

  /// No description provided for @achievement_desc_two_months.
  ///
  /// In en, this message translates to:
  /// **'2 months! Your lung capacity has significantly increased.'**
  String get achievement_desc_two_months;

  /// No description provided for @achievement_title_three_months.
  ///
  /// In en, this message translates to:
  /// **'Mental Transformation'**
  String get achievement_title_three_months;

  /// No description provided for @achievement_desc_three_months.
  ///
  /// In en, this message translates to:
  /// **'3 months! Your self-investment and mental clarity are at a great point.'**
  String get achievement_desc_three_months;

  /// No description provided for @achievement_title_six_months.
  ///
  /// In en, this message translates to:
  /// **'Halfway There'**
  String get achievement_title_six_months;

  /// No description provided for @achievement_desc_six_months.
  ///
  /// In en, this message translates to:
  /// **'6 months! Smoking is now a distant memory for you.'**
  String get achievement_desc_six_months;

  /// No description provided for @achievement_title_nine_months.
  ///
  /// In en, this message translates to:
  /// **'Regeneration'**
  String get achievement_title_nine_months;

  /// No description provided for @achievement_desc_nine_months.
  ///
  /// In en, this message translates to:
  /// **'9 months! Your body has almost completely renewed itself.'**
  String get achievement_desc_nine_months;

  /// No description provided for @achievement_title_one_year.
  ///
  /// In en, this message translates to:
  /// **'Golden Year'**
  String get achievement_title_one_year;

  /// No description provided for @achievement_desc_one_year.
  ///
  /// In en, this message translates to:
  /// **'A full year! You\'ve opened a brand new page in your life.'**
  String get achievement_desc_one_year;

  /// No description provided for @achievement_title_two_years.
  ///
  /// In en, this message translates to:
  /// **'Master of Will'**
  String get achievement_title_two_years;

  /// No description provided for @achievement_desc_two_years.
  ///
  /// In en, this message translates to:
  /// **'2 years! You have built an unshakable character and discipline.'**
  String get achievement_desc_two_years;

  /// No description provided for @achievement_title_three_years.
  ///
  /// In en, this message translates to:
  /// **'Unlock Potential'**
  String get achievement_title_three_years;

  /// No description provided for @achievement_desc_three_years.
  ///
  /// In en, this message translates to:
  /// **'3 years! You\'ve pushed your limits and reached a whole new level.'**
  String get achievement_desc_three_years;

  /// No description provided for @achievement_title_five_years.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Freedom'**
  String get achievement_title_five_years;

  /// No description provided for @achievement_desc_five_years.
  ///
  /// In en, this message translates to:
  /// **'5 years! Your risks are now almost the same as non-smokers.'**
  String get achievement_desc_five_years;

  /// No description provided for @achievement_title_ten_years.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get achievement_title_ten_years;

  /// No description provided for @achievement_desc_ten_years.
  ///
  /// In en, this message translates to:
  /// **'10 years! You are now a legend of this struggle.'**
  String get achievement_desc_ten_years;

  /// No description provided for @achievement_title_fifteen_years.
  ///
  /// In en, this message translates to:
  /// **'Unshakable Legacy'**
  String get achievement_title_fifteen_years;

  /// No description provided for @achievement_desc_fifteen_years.
  ///
  /// In en, this message translates to:
  /// **'15 years! Your success will be an undying light and inspiration for generations.'**
  String get achievement_desc_fifteen_years;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @welcomeBackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back please login to your account'**
  String get welcomeBackSubtitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new account to join ZeroSmoke'**
  String get signUpSubtitle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'User Name / Email'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get orContinueWith;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @signupText.
  ///
  /// In en, this message translates to:
  /// **'Signup'**
  String get signupText;

  /// No description provided for @createdBy.
  ///
  /// In en, this message translates to:
  /// **'Created by ZeroSmoke'**
  String get createdBy;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'tr',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
