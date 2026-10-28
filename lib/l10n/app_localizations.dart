import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ru'),
    Locale('tr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Breath+'**
  String get appTitle;

  /// No description provided for @appBrandName.
  ///
  /// In en, this message translates to:
  /// **'Breath+'**
  String get appBrandName;

  /// No description provided for @appSlogan.
  ///
  /// In en, this message translates to:
  /// **'LEAVE THE SMOKE,'**
  String get appSlogan;

  /// No description provided for @appSloganSub.
  ///
  /// In en, this message translates to:
  /// **'BREATHE FREELY.'**
  String get appSloganSub;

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
  /// **'Create a new account to join Nefes+'**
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
  /// **'Created by Nefes+'**
  String get createdBy;

  /// No description provided for @motivationOptionHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get motivationOptionHealth;

  /// No description provided for @motivationOptionSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get motivationOptionSavings;

  /// No description provided for @motivationOptionFamily.
  ///
  /// In en, this message translates to:
  /// **'Family & Loved Ones'**
  String get motivationOptionFamily;

  /// No description provided for @motivationOptionPerformance.
  ///
  /// In en, this message translates to:
  /// **'Sports / Performance'**
  String get motivationOptionPerformance;

  /// No description provided for @crisisOptionMorningCoffee.
  ///
  /// In en, this message translates to:
  /// **'Morning Coffee'**
  String get crisisOptionMorningCoffee;

  /// No description provided for @crisisOptionAfterMeal.
  ///
  /// In en, this message translates to:
  /// **'After Meal'**
  String get crisisOptionAfterMeal;

  /// No description provided for @crisisOptionWorkStress.
  ///
  /// In en, this message translates to:
  /// **'Work Stress'**
  String get crisisOptionWorkStress;

  /// No description provided for @crisisOptionNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get crisisOptionNight;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Clear the Smoke, Discover Life'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Take your first step for a stronger you. Unlock your potential on this path to freedom.'**
  String get onboardingStep1Desc;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Personal Info & Quit Date'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Daily Consumption Details'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Economic Values & History'**
  String get onboardingStep4Title;

  /// No description provided for @onboardingStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Your Main Motivation'**
  String get onboardingStep5Title;

  /// No description provided for @onboardingStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Select the reason that most encouraged you to make this decision:'**
  String get onboardingStep5Desc;

  /// No description provided for @onboardingStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Your Critical Crisis Hour'**
  String get onboardingStep6Title;

  /// No description provided for @onboardingStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'Select the moment when your urge to smoke is most intense:'**
  String get onboardingStep6Desc;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kadir Can'**
  String get nameHint;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your First and Last Name'**
  String get nameLabel;

  /// No description provided for @cigarettesPerDayHint.
  ///
  /// In en, this message translates to:
  /// **'20'**
  String get cigarettesPerDayHint;

  /// No description provided for @cigarettesPerDayLabel.
  ///
  /// In en, this message translates to:
  /// **'How many cigarettes did you smoke a day?'**
  String get cigarettesPerDayLabel;

  /// No description provided for @packPriceLabel2.
  ///
  /// In en, this message translates to:
  /// **'Current pack price'**
  String get packPriceLabel2;

  /// No description provided for @yearsSmokedLabel2.
  ///
  /// In en, this message translates to:
  /// **'How many years have you been smoking?'**
  String get yearsSmokedLabel2;

  /// No description provided for @datePickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Quit Date and Time'**
  String get datePickerLabel;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @buttonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get buttonContinue;

  /// No description provided for @buttonGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get buttonGetStarted;

  /// No description provided for @certificatesTitle.
  ///
  /// In en, this message translates to:
  /// **'MY CERTIFICATES'**
  String get certificatesTitle;

  /// No description provided for @searchCertificateHint.
  ///
  /// In en, this message translates to:
  /// **'Search certificate or day...'**
  String get searchCertificateHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get filterEarned;

  /// No description provided for @filterLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get filterLocked;

  /// No description provided for @certificateNotFound.
  ///
  /// In en, this message translates to:
  /// **'Certificate Not Found'**
  String get certificateNotFound;

  /// No description provided for @certificateNotFoundQuery.
  ///
  /// In en, this message translates to:
  /// **'No certificate found for \'{query}\'.'**
  String certificateNotFoundQuery(String query);

  /// No description provided for @certificateNotFoundFilter.
  ///
  /// In en, this message translates to:
  /// **'No certificate to show in the selected filter category.'**
  String get certificateNotFoundFilter;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @targetTime.
  ///
  /// In en, this message translates to:
  /// **'Target: {target} • {percent}% Completed'**
  String targetTime(String target, int percent);

  /// No description provided for @earnedTime.
  ///
  /// In en, this message translates to:
  /// **'EARNED • {target}'**
  String earnedTime(String target);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get completed;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'LOCKED'**
  String get locked;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'IN PROGRESS'**
  String get inProgress;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @shareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Certificate is being prepared for sharing... 📄'**
  String get shareSuccess;

  /// No description provided for @downloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Certificate is downloading in high quality... 🖼️'**
  String get downloadSuccess;

  /// No description provided for @biologicalTarget.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING BIOLOGICAL TARGET'**
  String get biologicalTarget;

  /// No description provided for @suppressUrge.
  ///
  /// In en, this message translates to:
  /// **'SUPPRESS URGE'**
  String get suppressUrge;

  /// No description provided for @totalSavingsEarned.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SAVINGS EARNED'**
  String get totalSavingsEarned;

  /// No description provided for @totalNotSmoked.
  ///
  /// In en, this message translates to:
  /// **'TOTAL CIGARETTES NOT SMOKED'**
  String get totalNotSmoked;

  /// No description provided for @totalNotSmokedSub.
  ///
  /// In en, this message translates to:
  /// **'Not Smoked'**
  String get totalNotSmokedSub;

  /// No description provided for @savingsEarned.
  ///
  /// In en, this message translates to:
  /// **'SAVINGS EARNED'**
  String get savingsEarned;

  /// No description provided for @shareAchievement.
  ///
  /// In en, this message translates to:
  /// **'SHARE ACHIEVEMENT'**
  String get shareAchievement;

  /// No description provided for @achievementShared.
  ///
  /// In en, this message translates to:
  /// **'{title} achievement shared'**
  String achievementShared(String title);

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @financialSavingsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'FINANCIAL GAIN'**
  String get financialSavingsCardTitle;

  /// No description provided for @cigarettesNotSmokedCardTitle.
  ///
  /// In en, this message translates to:
  /// **'CIGARETTES NOT SMOKED'**
  String get cigarettesNotSmokedCardTitle;

  /// No description provided for @pieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get pieces;

  /// No description provided for @upcomingBiologicalTarget.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING BIOLOGICAL TARGET'**
  String get upcomingBiologicalTarget;

  /// No description provided for @dreamChest.
  ///
  /// In en, this message translates to:
  /// **'DREAM CHEST'**
  String get dreamChest;

  /// No description provided for @cravingsSuppression.
  ///
  /// In en, this message translates to:
  /// **'SUPPRESS URGE'**
  String get cravingsSuppression;

  /// No description provided for @oneMinuteDeepBreathing.
  ///
  /// In en, this message translates to:
  /// **'1 Minute Deep Breathing'**
  String get oneMinuteDeepBreathing;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get weeks;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get months;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get years;

  /// No description provided for @greetingMorning1.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {userName}! Let\'s make today a great smoke-free day.'**
  String greetingMorning1(String userName);

  /// No description provided for @greetingMorning2.
  ///
  /// In en, this message translates to:
  /// **'Rise and shine, {userName}! Start your day fresh and healthy.'**
  String greetingMorning2(String userName);

  /// No description provided for @greetingMorning3.
  ///
  /// In en, this message translates to:
  /// **'A new day, a new victory! Keep it up, {userName}.'**
  String greetingMorning3(String userName);

  /// No description provided for @greetingMorning4.
  ///
  /// In en, this message translates to:
  /// **'Good morning {userName}; your lungs are thanking you for fresh air today.'**
  String greetingMorning4(String userName);

  /// No description provided for @greetingNoon1.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {userName}! Keep up the great work.'**
  String greetingNoon1(String userName);

  /// No description provided for @greetingNoon2.
  ///
  /// In en, this message translates to:
  /// **'Halfway through the day! Stay strong, {userName}.'**
  String greetingNoon2(String userName);

  /// No description provided for @greetingNoon3.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon {userName}; every hour counts toward your freedom.'**
  String greetingNoon3(String userName);

  /// No description provided for @greetingNoon4.
  ///
  /// In en, this message translates to:
  /// **'You are doing amazing today, {userName}!'**
  String greetingNoon4(String userName);

  /// No description provided for @greetingEvening1.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {userName}! Another successful day in the books.'**
  String greetingEvening1(String userName);

  /// No description provided for @greetingEvening2.
  ///
  /// In en, this message translates to:
  /// **'The day is winding down. Great job staying clean, {userName}.'**
  String greetingEvening2(String userName);

  /// No description provided for @greetingEvening3.
  ///
  /// In en, this message translates to:
  /// **'Good evening {userName}; rest well and celebrate your progress.'**
  String greetingEvening3(String userName);

  /// No description provided for @greetingEvening4.
  ///
  /// In en, this message translates to:
  /// **'You conquered today, {userName}. Have a peaceful evening.'**
  String greetingEvening4(String userName);

  /// No description provided for @greetingNight1.
  ///
  /// In en, this message translates to:
  /// **'Good night, {userName}! Sleep well and wake up stronger.'**
  String greetingNight1(String userName);

  /// No description provided for @greetingNight2.
  ///
  /// In en, this message translates to:
  /// **'Another day smoke-free. Good night, {userName}.'**
  String greetingNight2(String userName);

  /// No description provided for @greetingNight3.
  ///
  /// In en, this message translates to:
  /// **'Rest easy, {userName}. Your body is healing while you sleep.'**
  String greetingNight3(String userName);

  /// No description provided for @greetingNight4.
  ///
  /// In en, this message translates to:
  /// **'Sweet dreams, {userName}. Tomorrow is another step forward.'**
  String greetingNight4(String userName);

  /// No description provided for @greetingCrisisApproaching.
  ///
  /// In en, this message translates to:
  /// **'The critical hour is approaching {userName}; grab a glass of water and focus on your willpower! 🛡️'**
  String greetingCrisisApproaching(String userName);

  /// No description provided for @greetingWaterReminder.
  ///
  /// In en, this message translates to:
  /// **'Good day, {userName}; have you had a glass of water to refresh your lungs and body? 💧'**
  String greetingWaterReminder(String userName);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {userName}'**
  String greetingMorning(String userName);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {userName}'**
  String greetingAfternoon(String userName);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {userName}'**
  String greetingEvening(String userName);

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Have a peaceful night, {userName}'**
  String greetingNight(String userName);

  /// No description provided for @greetingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get greetingWelcome;

  /// No description provided for @setRewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a Reward for Yourself with Your Savings'**
  String get setRewardTitle;

  /// No description provided for @setRewardDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap to select your goal using your accumulated funds.'**
  String get setRewardDesc;

  /// No description provided for @goalRemainingInfo.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount} ({percent}% completed)'**
  String goalRemainingInfo(String amount, int percent);

  /// No description provided for @goalReachedInfo.
  ///
  /// In en, this message translates to:
  /// **'Goal Reached! 🎉 ({percent}% completed)'**
  String goalReachedInfo(int percent);

  /// No description provided for @aboutAppTitle.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get aboutAppTitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Nefes+'**
  String get aboutTitle;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Nefes+ is an innovative digital discipline and performance assistant designed to strengthen your willpower, protect your health, and safeguard your budget.'**
  String get aboutDescription;

  /// No description provided for @developerLabel.
  ///
  /// In en, this message translates to:
  /// **'Developer: Kadir Cansaray'**
  String get developerLabel;

  /// No description provided for @developerEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Developer email copied 📧'**
  String get developerEmailCopied;

  /// No description provided for @allRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Nefes+. All rights reserved.'**
  String get allRightsReserved;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get profileTitle;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated! 🎉'**
  String get profilePhotoUpdated;

  /// No description provided for @selectProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Select Profile Photo'**
  String get selectProfilePhoto;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @premiumMember.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM MEMBER'**
  String get premiumMember;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @secureSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get secureSignOut;

  /// No description provided for @criticalOperations.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL OPERATIONS'**
  String get criticalOperations;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete My Account'**
  String get deleteAccount;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'New Password (Min 6 characters)'**
  String get newPasswordHint;

  /// No description provided for @authReasonChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Please authenticate to change your password'**
  String get authReasonChangePassword;

  /// No description provided for @authReasonDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Please authenticate to delete your account'**
  String get authReasonDeleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account and all data? This action cannot be undone.'**
  String get deleteAccountConfirmation;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'DELETE ACCOUNT'**
  String get deleteAccountConfirmButton;

  /// No description provided for @passwordUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated successfully'**
  String get passwordUpdateSuccess;

  /// No description provided for @quitInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'My Quit Details'**
  String get quitInfoTitle;

  /// No description provided for @habitAndHistory.
  ///
  /// In en, this message translates to:
  /// **'Habit & History'**
  String get habitAndHistory;

  /// No description provided for @quitTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Quit Time'**
  String get quitTimeLabel;

  /// No description provided for @dailySmokedLabel.
  ///
  /// In en, this message translates to:
  /// **'Smoked Daily'**
  String get dailySmokedLabel;

  /// No description provided for @packSizeInPackLabel.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes Per Pack'**
  String get packSizeInPackLabel;

  /// No description provided for @yearsSmokedLabelFull.
  ///
  /// In en, this message translates to:
  /// **'Duration of Smoking (Years)'**
  String get yearsSmokedLabelFull;

  /// No description provided for @financialSettings.
  ///
  /// In en, this message translates to:
  /// **'Financial Settings'**
  String get financialSettings;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @currentPackPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Pack Price'**
  String get currentPackPriceLabel;

  /// No description provided for @financialNote.
  ///
  /// In en, this message translates to:
  /// **'💡 Updated pack price will be reflected in savings calculations starting today.'**
  String get financialNote;

  /// No description provided for @timePerCigaretteLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration per Cigarette (Min)'**
  String get timePerCigaretteLabel;

  /// No description provided for @psychologyAndStrategy.
  ///
  /// In en, this message translates to:
  /// **'Psychology & Strategy'**
  String get psychologyAndStrategy;

  /// No description provided for @criticalCrisisHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Critical Crisis Times'**
  String get criticalCrisisHoursLabel;

  /// No description provided for @primaryMotivationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Primary Motivations'**
  String get primaryMotivationsLabel;

  /// No description provided for @personalVictoryNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Personal Victory Note'**
  String get personalVictoryNoteLabel;

  /// No description provided for @personalVictoryNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write your promise to yourself here...'**
  String get personalVictoryNoteHint;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @savedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved!'**
  String get savedSuccess;

  /// No description provided for @infoUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your information was successfully updated! 🎉'**
  String get infoUpdatedSuccess;

  /// No description provided for @invalidDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Quit Date'**
  String get invalidDateTitle;

  /// No description provided for @invalidDateBody.
  ///
  /// In en, this message translates to:
  /// **'Quit date and time cannot be in the future. Please select today or a past date.'**
  String get invalidDateBody;

  /// No description provided for @invalidInputsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Input Data'**
  String get invalidInputsTitle;

  /// No description provided for @invalidInputsBody.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes per day, pack size, and pack price cannot be negative or zero. Please enter valid positive numbers.'**
  String get invalidInputsBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @languageAndRegionSelection.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE & REGION SELECTION'**
  String get languageAndRegionSelection;

  /// No description provided for @typographyFontTitle.
  ///
  /// In en, this message translates to:
  /// **'TYPOGRAPHY FONT'**
  String get typographyFontTitle;

  /// No description provided for @typographyFontLabel.
  ///
  /// In en, this message translates to:
  /// **'Typography Font'**
  String get typographyFontLabel;

  /// No description provided for @notificationsAndAlerts.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Alerts'**
  String get notificationsAndAlerts;

  /// No description provided for @notificationsAndAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Reminders and motivational messages'**
  String get notificationsAndAlertsSub;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @pushNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Get notified on important milestones'**
  String get pushNotificationsSub;

  /// No description provided for @customScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Notification Schedule'**
  String get customScheduleTitle;

  /// No description provided for @customScheduleSub.
  ///
  /// In en, this message translates to:
  /// **'Receive support messages at custom times'**
  String get customScheduleSub;

  /// No description provided for @languageAndRegion.
  ///
  /// In en, this message translates to:
  /// **'Language & Region'**
  String get languageAndRegion;

  /// No description provided for @preparingCertificateShare.
  ///
  /// In en, this message translates to:
  /// **'Certificate image is being prepared for sharing... 🖼️'**
  String get preparingCertificateShare;

  /// No description provided for @downloadingCertificate.
  ///
  /// In en, this message translates to:
  /// **'Downloading certificate to your device... 💾'**
  String get downloadingCertificate;

  /// No description provided for @certificateSaved.
  ///
  /// In en, this message translates to:
  /// **'Certificate saved: {path} 🖼️'**
  String certificateSaved(String path);

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'SHARE'**
  String get shareAction;

  /// No description provided for @oneHour.
  ///
  /// In en, this message translates to:
  /// **'1 HOUR'**
  String get oneHour;

  /// No description provided for @daysCompleted.
  ///
  /// In en, this message translates to:
  /// **'{days} DAYS Completed'**
  String daysCompleted(String days);

  /// No description provided for @targetDays.
  ///
  /// In en, this message translates to:
  /// **'Target: {days} DAYS'**
  String targetDays(String days);

  /// No description provided for @rankPureBreath.
  ///
  /// In en, this message translates to:
  /// **'PURE BREATH'**
  String get rankPureBreath;

  /// No description provided for @rankSteelWill.
  ///
  /// In en, this message translates to:
  /// **'STEEL WILL'**
  String get rankSteelWill;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @dashboardSmokeFreeTime.
  ///
  /// In en, this message translates to:
  /// **'SMOKE-FREE TIME'**
  String get dashboardSmokeFreeTime;

  /// No description provided for @dashboardLifeGained.
  ///
  /// In en, this message translates to:
  /// **'LIFE GAINED'**
  String get dashboardLifeGained;

  /// No description provided for @dashboardNotSmoked.
  ///
  /// In en, this message translates to:
  /// **'CIGARETTES NOT SMOKED'**
  String get dashboardNotSmoked;

  /// No description provided for @dashboardTotalSavings.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SAVINGS'**
  String get dashboardTotalSavings;

  /// No description provided for @dashboardCleanBreath.
  ///
  /// In en, this message translates to:
  /// **'CLEAN BREATH'**
  String get dashboardCleanBreath;

  /// No description provided for @dashboardCurrentRank.
  ///
  /// In en, this message translates to:
  /// **'CURRENT RANK'**
  String get dashboardCurrentRank;

  /// No description provided for @dashboardWillpowerStreak.
  ///
  /// In en, this message translates to:
  /// **'WILLPOWER STREAK'**
  String get dashboardWillpowerStreak;

  /// No description provided for @dashboardHealthPurification.
  ///
  /// In en, this message translates to:
  /// **'HEALTH DETOX'**
  String get dashboardHealthPurification;

  /// No description provided for @dashboardEarningPower.
  ///
  /// In en, this message translates to:
  /// **'INVESTMENT POWER'**
  String get dashboardEarningPower;

  /// No description provided for @dashboardSelectMood.
  ///
  /// In en, this message translates to:
  /// **'SELECT MOOD'**
  String get dashboardSelectMood;

  /// No description provided for @waterAdd.
  ///
  /// In en, this message translates to:
  /// **'ADD WATER'**
  String get waterAdd;

  /// No description provided for @waterSubtract.
  ///
  /// In en, this message translates to:
  /// **'SUBTRACT WATER'**
  String get waterSubtract;

  /// No description provided for @waterSettings.
  ///
  /// In en, this message translates to:
  /// **'WATER SETTINGS'**
  String get waterSettings;

  /// No description provided for @waterDailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Daily Water Goal'**
  String get waterDailyTarget;

  /// No description provided for @waterPeriodicReminder.
  ///
  /// In en, this message translates to:
  /// **'Periodic Water Reminder'**
  String get waterPeriodicReminder;

  /// No description provided for @waterGoalCheckReminder.
  ///
  /// In en, this message translates to:
  /// **'End-of-Day Goal Check'**
  String get waterGoalCheckReminder;

  /// No description provided for @waterAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'💧 {amount} ml water added'**
  String waterAddedMessage(int amount);

  /// No description provided for @waterSubtractedMessage.
  ///
  /// In en, this message translates to:
  /// **'💧 {amount} ml water subtracted'**
  String waterSubtractedMessage(int amount);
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
        'ar',
        'de',
        'en',
        'es',
        'fr',
        'it',
        'ja',
        'ru',
        'tr'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
