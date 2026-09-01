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
}
