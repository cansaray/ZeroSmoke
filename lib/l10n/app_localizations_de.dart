// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'ZeroSmoke';

  @override
  String get onboardingTitle => 'Ein neuer Anfang';

  @override
  String get onboardingSubtitle =>
      'Machen Sie den ersten Schritt, um die Natur und Ihre Gesundheit zu schützen.';

  @override
  String get quitDateLabel => 'Wann haben Sie aufgehört? (Datum und Uhrzeit)';

  @override
  String get dailyConsumptionLabel =>
      'Wie viele Zigaretten am Tag haben Sie geraucht?';

  @override
  String get packSizeLabel => 'Wie viele Zigaretten sind in einer Packung?';

  @override
  String get packPriceLabel => 'Wie viel kostet eine Packung Zigaretten?';

  @override
  String get minutesPerCigaretteLabel =>
      'Wie lange dauert es, eine Zigarette zu rauchen? (Minuten)';

  @override
  String get startJourneyButton => 'Reise beginnen';

  @override
  String get settingsTitle => 'Allgemeine Einstellungen';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get fontLabel => 'Schriftart';

  @override
  String get navPanel => 'PANEL';

  @override
  String get navHealth => 'Gesundheit';

  @override
  String get onboardingQuitDateHint =>
      'Wann genau haben Sie diese bedeutungsvolle Reise begonnen?';

  @override
  String get onboardingConsumptionHint =>
      'Wie viele Zigaretten haben Sie durchschnittlich pro Tag geraucht?';

  @override
  String get onboardingPackSizeHint =>
      'Wie viele Zigaretten sind in der Packung?';

  @override
  String get onboardingYearsHint => 'Wie viele Jahre haben Sie geraucht?';

  @override
  String get onboardingPriceHint => 'Wie viel kostet eine Packung aktuell?';

  @override
  String get navStats => 'Statistiken';

  @override
  String get navAchievements => 'Erfolge';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get tourTitle => 'INTERAKTIVE TOUR';

  @override
  String get tourSubtitle =>
      'Möchten Sie eine kurze Tour machen, um die App zu entdecken?';

  @override
  String get tourStart => 'TOUR STARTEN';

  @override
  String get tourSkip => 'ÜBERSPRINGEN';

  @override
  String get onboardingSectionStrategy => 'STRATEGIE';

  @override
  String get onboardingSectionMetrics => 'VERBRAUCHSMETRIKEN';

  @override
  String get onboardingSectionEconomics => 'WIRTSCHAFT';

  @override
  String get onboardingSectionReward => 'BELOHNUNGSSYSTEM (TRAUMTRUHE)';

  @override
  String get yearsSmokedLabel => 'Gerauchte Jahre';

  @override
  String get dreamGoalLabel => 'Ihr Ziel (z. B. iPhone 16)';

  @override
  String get dreamCostLabel => 'Zielpreis (\$)';

  @override
  String get requiredField => 'Erforderlich';

  @override
  String dashboardTotalVolume(String days) {
    return 'GESAMTVOLUMEN: $days TAGE';
  }

  @override
  String get dashboardBiologicalRecovery => 'BIOLOGISCHE ERHOLUNG';

  @override
  String get showcaseSettings =>
      'Verwalten Sie die Anwendungseinstellungen von hier aus.';

  @override
  String get showcaseStreak => 'Verfolgen Sie Ihre rauchfreie Zeit sofort.';

  @override
  String get showcaseUrge =>
      'Drücken Sie diese Taste für Unterstützung, wenn Sie das Verlangen nach einer Zigarette verspüren.';

  @override
  String get streakTitle => 'DAUER DER SERIE';

  @override
  String get yearUnit => 'JAHR';

  @override
  String get monthUnit => 'MONAT';

  @override
  String get weekUnit => 'WO';

  @override
  String get dayUnit => 'TAG';

  @override
  String get hourShort => 'h';

  @override
  String get minuteShort => 'm';

  @override
  String get secondShort => 's';

  @override
  String get deficitTitle => 'HISTORISCHES GUTHABEN';

  @override
  String get burntMoney => 'VERBRANNTES GELD';

  @override
  String get savingsTitle => 'FINANZIELLER GEWINN';

  @override
  String get errorPrefix => 'Fehler';

  @override
  String get dreamGoalDefault => 'Apple Watch';

  @override
  String errorSavingData(String error) {
    return 'Fehler beim Speichern der Daten: $error';
  }

  @override
  String get healthBloodPressure => 'Blutdruck';

  @override
  String get healthOxygenLevel => 'Sauerstoffgehalt';

  @override
  String get healthTasteSmell => 'Geschmack & Geruch';

  @override
  String get healthLungCapacity => 'Lungenkapazität';

  @override
  String get achievementsTitle => 'Erfolge';

  @override
  String daysCount(String count) {
    return '$count Tage';
  }

  @override
  String get achievement_title_first_day => 'Erster Schritt';

  @override
  String get achievement_desc_first_day =>
      'Die ersten 24 Stunden ohne Rauchen!';

  @override
  String get achievement_title_three_days => 'Entschlossen';

  @override
  String get achievement_desc_three_days =>
      'Sie sind seit 3 Tagen rauchfrei. Ihr Körper gewöhnt sich an den Sauerstoff.';

  @override
  String get achievement_title_one_week => 'Sprössling';

  @override
  String get achievement_desc_one_week =>
      'Eine ganze Woche! Ihr Baum ist jetzt ein Setzling.';

  @override
  String get achievement_title_one_month => 'Eiserner Wille';

  @override
  String get achievement_desc_one_month =>
      'Sie haben einen Monat lang nicht geraucht. Ihre Ersparnisse sind beeindruckend.';

  @override
  String get achievement_title_two_months => 'Atemfreiheit';

  @override
  String get achievement_desc_two_months =>
      '2 Monate! Ihre Lungenkapazität hat sich deutlich erhöht.';

  @override
  String get achievement_title_three_months => 'Naturfreundlich';

  @override
  String get achievement_desc_three_months =>
      '3 Monate! Ihr Beitrag zur Umwelt und zu Ihrer Gesundheit ist großartig.';

  @override
  String get achievement_title_six_months => 'Halbzeit';

  @override
  String get achievement_desc_six_months =>
      '6 Monate! Rauchen ist für Sie jetzt nur noch eine ferne Erinnerung.';

  @override
  String get achievement_title_nine_months => 'Regeneration';

  @override
  String get achievement_desc_nine_months =>
      '9 Monate! Ihr Körper hat sich fast vollständig erneuert.';

  @override
  String get achievement_title_one_year => 'Goldenes Jahr';

  @override
  String get achievement_desc_one_year =>
      'Ein ganzes Jahr! Sie haben ein völlig neues Kapitel in Ihrem Leben aufgeschlagen.';

  @override
  String get achievement_title_two_years => 'Meisterförster';

  @override
  String get achievement_desc_two_years =>
      '2 Jahre! Sie haben praktisch einen kleinen Wald gepflanzt.';

  @override
  String get achievement_title_three_years => 'Naturschützer';

  @override
  String get achievement_desc_three_years =>
      '3 Jahre! Ihr Atem war noch nie so frisch.';

  @override
  String get achievement_title_five_years => 'Lebenslange Freiheit';

  @override
  String get achievement_desc_five_years =>
      '5 Jahre! Ihr Risiko ist jetzt fast so gering wie das von Nichtrauchern.';

  @override
  String get achievement_title_ten_years => 'Legende';

  @override
  String get achievement_desc_ten_years =>
      '10 Jahre! Sie sind jetzt eine Legende dieses Kampfes.';

  @override
  String get achievement_title_fifteen_years => 'Unsterblicher Wald';

  @override
  String get achievement_desc_fifteen_years =>
      '15 Jahre! Der von Ihnen geschaffene Wald wird für alle Generationen ein Vorbild sein.';

  @override
  String get login => 'Anmelden';

  @override
  String get signUp => 'Registrieren';

  @override
  String get welcomeBackSubtitle =>
      'Willkommen zurück, bitte melden Sie sich an';

  @override
  String get signUpSubtitle =>
      'Erstellen Sie ein neues Konto, um ZeroSmoke beizutreten';

  @override
  String get emailHint => 'Benutzername / E-Mail';

  @override
  String get passwordHint => 'Passwort';

  @override
  String get rememberMe => 'Angemeldet bleiben';

  @override
  String get orContinueWith => 'oder weiter mit';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String get dontHaveAccount => 'Sie haben noch kein Konto? ';

  @override
  String get alreadyHaveAccount => 'Sie haben bereits ein Konto? ';

  @override
  String get signupText => 'Registrieren';

  @override
  String get createdBy => 'Erstellt von ZeroSmoke';

  @override
  String get motivationOptionHealth => 'Health (DE)';

  @override
  String get motivationOptionSavings => 'Savings (DE)';

  @override
  String get motivationOptionFamily => 'Family & Loved Ones (DE)';

  @override
  String get motivationOptionPerformance => 'Sports / Performance (DE)';

  @override
  String get crisisOptionMorningCoffee => 'Morning Coffee (DE)';

  @override
  String get crisisOptionAfterMeal => 'After Meal (DE)';

  @override
  String get crisisOptionWorkStress => 'Work Stress (DE)';

  @override
  String get crisisOptionNight => 'Night (DE)';

  @override
  String get onboardingStep1Title => 'Clear the Smoke, Discover Life (DE)';

  @override
  String get onboardingStep1Desc =>
      'Take your first step for a stronger you. Unlock your potential on this path to freedom. (DE)';

  @override
  String get onboardingStep2Title => 'Personal Info & Quit Date (DE)';

  @override
  String get onboardingStep3Title => 'Daily Consumption Details (DE)';

  @override
  String get onboardingStep4Title => 'Economic Values & History (DE)';

  @override
  String get onboardingStep5Title => 'Your Main Motivation (DE)';

  @override
  String get onboardingStep5Desc =>
      'Select the reason that most encouraged you to make this decision: (DE)';

  @override
  String get onboardingStep6Title => 'Your Critical Crisis Hour (DE)';

  @override
  String get onboardingStep6Desc =>
      'Select the moment when your urge to smoke is most intense: (DE)';

  @override
  String get nameHint => 'e.g. Kadir Can (DE)';

  @override
  String get nameLabel => 'Your First and Last Name (DE)';

  @override
  String get cigarettesPerDayHint => '20 (DE)';

  @override
  String get cigarettesPerDayLabel =>
      'How many cigarettes did you smoke a day? (DE)';

  @override
  String get packPriceLabel2 => 'Current pack price (DE)';

  @override
  String get yearsSmokedLabel2 => 'How many years have you been smoking? (DE)';

  @override
  String get datePickerLabel => 'Quit Date and Time (DE)';

  @override
  String get selectDate => 'Select Date (DE)';

  @override
  String get buttonContinue => 'Continue (DE)';

  @override
  String get buttonGetStarted => 'Get Started (DE)';

  @override
  String get certificatesTitle => 'MY CERTIFICATES (DE)';

  @override
  String get searchCertificateHint => 'Search certificate or day... (DE)';

  @override
  String get filterAll => 'All (DE)';

  @override
  String get filterEarned => 'Earned (DE)';

  @override
  String get filterLocked => 'Locked (DE)';

  @override
  String get certificateNotFound => 'Certificate Not Found (DE)';

  @override
  String certificateNotFoundQuery(String query) {
    return 'No certificate found for \'$query\'. (DE)';
  }

  @override
  String get certificateNotFoundFilter =>
      'No certificate to show in the selected filter category. (DE)';

  @override
  String get clearFilters => 'Clear Filters (DE)';

  @override
  String targetTime(String target, int percent) {
    return 'Target: $target • $percent% Completed (DE)';
  }

  @override
  String earnedTime(String target) {
    return 'EARNED • $target (DE)';
  }

  @override
  String get completed => 'COMPLETED (DE)';

  @override
  String get locked => 'LOCKED (DE)';

  @override
  String get inProgress => 'IN PROGRESS (DE)';

  @override
  String get preview => 'Preview (DE)';

  @override
  String get share => 'Share (DE)';

  @override
  String get download => 'Download (DE)';

  @override
  String get shareSuccess =>
      'Certificate is being prepared for sharing... 📄 (DE)';

  @override
  String get downloadSuccess =>
      'Certificate is downloading in high quality... 🖼️ (DE)';

  @override
  String get biologicalTarget => 'UPCOMING BIOLOGICAL TARGET (DE)';

  @override
  String get suppressUrge => 'SUPPRESS URGE (DE)';

  @override
  String get totalSavingsEarned => 'TOTAL SAVINGS EARNED (DE)';

  @override
  String get totalNotSmoked => 'TOTAL CIGARETTES NOT SMOKED (DE)';

  @override
  String get totalNotSmokedSub => 'Not Smoked (DE)';

  @override
  String get savingsEarned => 'SAVINGS EARNED (DE)';

  @override
  String get shareAchievement => 'SHARE ACHIEVEMENT (DE)';

  @override
  String achievementShared(String title) {
    return '$title achievement shared (DE)';
  }

  @override
  String get target => 'Target (DE)';

  @override
  String get cancel => 'Cancel (DE)';

  @override
  String get update => 'Update (DE)';

  @override
  String get save => 'Save (DE)';

  @override
  String get financialSavingsCardTitle => 'FINANCIAL GAIN';

  @override
  String get cigarettesNotSmokedCardTitle => 'CIGARETTES NOT SMOKED';

  @override
  String get pieces => 'Pieces';

  @override
  String get upcomingBiologicalTarget => 'UPCOMING BIOLOGICAL TARGET';

  @override
  String get dreamChest => 'DREAM CHEST';

  @override
  String get cravingsSuppression => 'SUPPRESS URGE';

  @override
  String get oneMinuteDeepBreathing => '1 Minute Deep Breathing';

  @override
  String get start => 'Start';

  @override
  String get days => 'Days';

  @override
  String get weeks => 'Weeks';

  @override
  String get months => 'Months';

  @override
  String get years => 'Years';

  @override
  String greetingMorning1(String userName) {
    return 'Good morning, $userName! Let\'s make today a great smoke-free day.';
  }

  @override
  String greetingMorning2(String userName) {
    return 'Rise and shine, $userName! Start your day fresh and healthy.';
  }

  @override
  String greetingMorning3(String userName) {
    return 'A new day, a new victory! Keep it up, $userName.';
  }

  @override
  String greetingMorning4(String userName) {
    return 'Good morning $userName; your lungs are thanking you for fresh air today.';
  }

  @override
  String greetingNoon1(String userName) {
    return 'Good afternoon, $userName! Keep up the great work.';
  }

  @override
  String greetingNoon2(String userName) {
    return 'Halfway through the day! Stay strong, $userName.';
  }

  @override
  String greetingNoon3(String userName) {
    return 'Good afternoon $userName; every hour counts toward your freedom.';
  }

  @override
  String greetingNoon4(String userName) {
    return 'You are doing amazing today, $userName!';
  }

  @override
  String greetingEvening1(String userName) {
    return 'Good evening, $userName! Another successful day in the books.';
  }

  @override
  String greetingEvening2(String userName) {
    return 'The day is winding down. Great job staying clean, $userName.';
  }

  @override
  String greetingEvening3(String userName) {
    return 'Good evening $userName; rest well and celebrate your progress.';
  }

  @override
  String greetingEvening4(String userName) {
    return 'You conquered today, $userName. Have a peaceful evening.';
  }

  @override
  String greetingNight1(String userName) {
    return 'Good night, $userName! Sleep well and wake up stronger.';
  }

  @override
  String greetingNight2(String userName) {
    return 'Another day smoke-free. Good night, $userName.';
  }

  @override
  String greetingNight3(String userName) {
    return 'Rest easy, $userName. Your body is healing while you sleep.';
  }

  @override
  String greetingNight4(String userName) {
    return 'Sweet dreams, $userName. Tomorrow is another step forward.';
  }

  @override
  String greetingCrisisApproaching(String userName) {
    return 'The critical hour is approaching $userName; grab a glass of water and focus on your willpower! 🛡️';
  }

  @override
  String greetingWaterReminder(String userName) {
    return 'Good day, $userName; have you had a glass of water to refresh your lungs and body? 💧';
  }

  @override
  String greetingMorning(String userName) {
    return 'Good morning, $userName';
  }

  @override
  String greetingAfternoon(String userName) {
    return 'Good afternoon, $userName';
  }

  @override
  String greetingEvening(String userName) {
    return 'Good evening, $userName';
  }

  @override
  String greetingNight(String userName) {
    return 'Have a peaceful night, $userName';
  }

  @override
  String get greetingWelcome => 'Welcome';

  @override
  String get setRewardTitle => 'Set a Reward for Yourself with Your Savings';

  @override
  String get setRewardDesc =>
      'Tap to select your goal using your accumulated funds.';

  @override
  String goalRemainingInfo(String amount, int percent) {
    return 'Remaining: $amount ($percent% completed)';
  }

  @override
  String goalReachedInfo(int percent) {
    return 'Goal Reached! 🎉 ($percent% completed)';
  }
}
