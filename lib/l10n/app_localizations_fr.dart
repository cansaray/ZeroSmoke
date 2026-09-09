// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'ZeroSmoke';

  @override
  String get onboardingTitle => 'Un nouveau départ';

  @override
  String get onboardingSubtitle =>
      'Faites le premier pas pour protéger la nature et votre santé.';

  @override
  String get quitDateLabel => 'Quand avez-vous arrêté ? (Date et heure)';

  @override
  String get dailyConsumptionLabel =>
      'Combien de cigarettes par jour fumiez-vous ?';

  @override
  String get packSizeLabel => 'Combien de cigarettes dans un paquet ?';

  @override
  String get packPriceLabel => 'Combien coûte un paquet de cigarettes ?';

  @override
  String get minutesPerCigaretteLabel =>
      'Combien de temps faut-il pour fumer une cigarette ? (minutes)';

  @override
  String get startJourneyButton => 'Commencer le voyage';

  @override
  String get settingsTitle => 'Paramètres généraux';

  @override
  String get languageLabel => 'Langue';

  @override
  String get fontLabel => 'Police';

  @override
  String get navPanel => 'Panneau';

  @override
  String get navHealth => 'Santé';

  @override
  String get onboardingQuitDateHint =>
      'À quelle date avez-vous commencé ce parcours significatif ?';

  @override
  String get onboardingConsumptionHint =>
      'Combien de cigarettes fumiez-vous en moyenne par jour ?';

  @override
  String get onboardingPackSizeHint =>
      'Combien de cigarettes contient le paquet ?';

  @override
  String get onboardingYearsHint => 'Depuis combien d\'années fumez-vous ?';

  @override
  String get onboardingPriceHint => 'Quel est le prix actuel d\'un paquet ?';

  @override
  String get navStats => 'Stats';

  @override
  String get navAchievements => 'Succès';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get tourTitle => 'VISITE INTERACTIVE';

  @override
  String get tourSubtitle =>
      'Faisons-nous une visite rapide pour explorer l\'application ?';

  @override
  String get tourStart => 'COMMENCER LA VISITE';

  @override
  String get tourSkip => 'PASSER';

  @override
  String get onboardingSectionStrategy => 'STRATÉGIE';

  @override
  String get onboardingSectionMetrics => 'MÉTRIQUES DE CONSOMMATION';

  @override
  String get onboardingSectionEconomics => 'ÉCONOMIE';

  @override
  String get onboardingSectionReward =>
      'SYSTÈME DE RÉCOMPENSE (COFFRE DE RÊVE)';

  @override
  String get yearsSmokedLabel => 'Années fumées';

  @override
  String get dreamGoalLabel => 'Votre objectif (ex : iPhone 16)';

  @override
  String get dreamCostLabel => 'Prix cible (\$)';

  @override
  String get requiredField => 'Obligatoire';

  @override
  String dashboardTotalVolume(String days) {
    return 'VOLUME TOTAL : $days JOURS';
  }

  @override
  String get dashboardBiologicalRecovery => 'RÉTABLISSEMENT BIOLOGIQUE';

  @override
  String get showcaseSettings => 'Gérez les paramètres de l\'application ici.';

  @override
  String get showcaseStreak =>
      'Suivez instantanément votre temps sans cigarette.';

  @override
  String get showcaseUrge =>
      'Appuyez sur ce bouton pour obtenir du soutien lorsque vous avez envie de fumer.';

  @override
  String get streakTitle => 'DURÉE DE LA SÉRIE';

  @override
  String get yearUnit => 'AN';

  @override
  String get monthUnit => 'MOIS';

  @override
  String get weekUnit => 'SEM';

  @override
  String get dayUnit => 'JOUR';

  @override
  String get hourShort => 'h';

  @override
  String get minuteShort => 'm';

  @override
  String get secondShort => 's';

  @override
  String get deficitTitle => 'BILAN HISTORIQUE';

  @override
  String get burntMoney => 'ARGENT BRÛLÉ';

  @override
  String get savingsTitle => 'GAIN FINANCIER';

  @override
  String get errorPrefix => 'Erreur';

  @override
  String get dreamGoalDefault => 'Apple Watch';

  @override
  String errorSavingData(String error) {
    return 'Erreur lors de l\'enregistrement des données : $error';
  }

  @override
  String get healthBloodPressure => 'Pression artérielle';

  @override
  String get healthOxygenLevel => 'Niveau d\'oxygène';

  @override
  String get healthTasteSmell => 'Goût & Odorat';

  @override
  String get healthLungCapacity => 'Capacité pulmonaire';

  @override
  String get achievementsTitle => 'Succès';

  @override
  String daysCount(String count) {
    return '$count jours';
  }

  @override
  String get achievement_title_first_day => 'Premier Pas';

  @override
  String get achievement_desc_first_day => 'Premières 24 heures sans fumer !';

  @override
  String get achievement_title_three_days => 'Déterminé';

  @override
  String get achievement_desc_three_days =>
      'Vous êtes propre depuis 3 jours. Votre corps s\'habitue à l\'oxygène.';

  @override
  String get achievement_title_one_week => 'Germination';

  @override
  String get achievement_desc_one_week =>
      'Une semaine complète ! Votre arbre est maintenant un jeune plant.';

  @override
  String get achievement_title_one_month => 'Volonté de Fer';

  @override
  String get achievement_desc_one_month =>
      'Vous n\'avez pas fumé depuis un mois. Vos économies sont impressionnantes.';

  @override
  String get achievement_title_two_months => 'Liberté de Respirer';

  @override
  String get achievement_desc_two_months =>
      '2 mois ! Votre capacité pulmonaire a considérablement augmenté.';

  @override
  String get achievement_title_three_months => 'Ami de la Nature';

  @override
  String get achievement_desc_three_months =>
      '3 mois ! Votre contribution à l\'environnement et à votre santé est remarquable.';

  @override
  String get achievement_title_six_months => 'À Mi-Chemin';

  @override
  String get achievement_desc_six_months =>
      '6 mois ! Fumer n\'est plus qu\'un lointain souvenir pour vous.';

  @override
  String get achievement_title_nine_months => 'Régénération';

  @override
  String get achievement_desc_nine_months =>
      '9 mois ! Votre corps s\'est presque entièrement renouvelé.';

  @override
  String get achievement_title_one_year => 'Année d\'Or';

  @override
  String get achievement_desc_one_year =>
      'Une année complète ! Vous avez ouvert une toute nouvelle page dans votre vie.';

  @override
  String get achievement_title_two_years => 'Maître Forestier';

  @override
  String get achievement_desc_two_years =>
      '2 ans ! Vous avez pratiquement fait pousser une petite forêt.';

  @override
  String get achievement_title_three_years => 'Protecteur de la Nature';

  @override
  String get achievement_desc_three_years =>
      '3 ans ! Votre souffle n\'a jamais été aussi pur.';

  @override
  String get achievement_title_five_years => 'Liberté à Vie';

  @override
  String get achievement_desc_five_years =>
      '5 ans ! Vos risques sont désormais presque les mêmes que ceux des non-fumeurs.';

  @override
  String get achievement_title_ten_years => 'Légende';

  @override
  String get achievement_desc_ten_years =>
      '10 ans ! Vous êtes désormais une légende de ce combat.';

  @override
  String get achievement_title_fifteen_years => 'Forêt Immortelle';

  @override
  String get achievement_desc_fifteen_years =>
      '15 ans ! La forêt que vous avez créée sera un exemple pour toutes les générations.';

  @override
  String get login => 'Connexion';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get welcomeBackSubtitle =>
      'Bon retour, veuillez vous connecter à votre compte';

  @override
  String get signUpSubtitle =>
      'Créez un nouveau compte pour rejoindre ZeroSmoke';

  @override
  String get emailHint => 'Nom d\'utilisateur / Email';

  @override
  String get passwordHint => 'Mot de passe';

  @override
  String get rememberMe => 'Se souvenir de moi';

  @override
  String get orContinueWith => 'ou continuer avec';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte ? ';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ? ';

  @override
  String get signupText => 'S\'inscrire';

  @override
  String get createdBy => 'Créé par ZeroSmoke';

  @override
  String get motivationOptionHealth => 'Health (FR)';

  @override
  String get motivationOptionSavings => 'Savings (FR)';

  @override
  String get motivationOptionFamily => 'Family & Loved Ones (FR)';

  @override
  String get motivationOptionPerformance => 'Sports / Performance (FR)';

  @override
  String get crisisOptionMorningCoffee => 'Morning Coffee (FR)';

  @override
  String get crisisOptionAfterMeal => 'After Meal (FR)';

  @override
  String get crisisOptionWorkStress => 'Work Stress (FR)';

  @override
  String get crisisOptionNight => 'Night (FR)';

  @override
  String get onboardingStep1Title => 'Clear the Smoke, Discover Life (FR)';

  @override
  String get onboardingStep1Desc =>
      'Take your first step for a stronger you. Unlock your potential on this path to freedom. (FR)';

  @override
  String get onboardingStep2Title => 'Personal Info & Quit Date (FR)';

  @override
  String get onboardingStep3Title => 'Daily Consumption Details (FR)';

  @override
  String get onboardingStep4Title => 'Economic Values & History (FR)';

  @override
  String get onboardingStep5Title => 'Your Main Motivation (FR)';

  @override
  String get onboardingStep5Desc =>
      'Select the reason that most encouraged you to make this decision: (FR)';

  @override
  String get onboardingStep6Title => 'Your Critical Crisis Hour (FR)';

  @override
  String get onboardingStep6Desc =>
      'Select the moment when your urge to smoke is most intense: (FR)';

  @override
  String get nameHint => 'e.g. Kadir Can (FR)';

  @override
  String get nameLabel => 'Your First and Last Name (FR)';

  @override
  String get cigarettesPerDayHint => '20 (FR)';

  @override
  String get cigarettesPerDayLabel =>
      'How many cigarettes did you smoke a day? (FR)';

  @override
  String get packPriceLabel2 => 'Current pack price (FR)';

  @override
  String get yearsSmokedLabel2 => 'How many years have you been smoking? (FR)';

  @override
  String get datePickerLabel => 'Quit Date and Time (FR)';

  @override
  String get selectDate => 'Select Date (FR)';

  @override
  String get buttonContinue => 'Continue (FR)';

  @override
  String get buttonGetStarted => 'Get Started (FR)';

  @override
  String get certificatesTitle => 'MY CERTIFICATES (FR)';

  @override
  String get searchCertificateHint => 'Search certificate or day... (FR)';

  @override
  String get filterAll => 'All (FR)';

  @override
  String get filterEarned => 'Earned (FR)';

  @override
  String get filterLocked => 'Locked (FR)';

  @override
  String get certificateNotFound => 'Certificate Not Found (FR)';

  @override
  String certificateNotFoundQuery(String query) {
    return 'No certificate found for \'$query\'. (FR)';
  }

  @override
  String get certificateNotFoundFilter =>
      'No certificate to show in the selected filter category. (FR)';

  @override
  String get clearFilters => 'Clear Filters (FR)';

  @override
  String targetTime(String target, int percent) {
    return 'Target: $target • $percent% Completed (FR)';
  }

  @override
  String earnedTime(String target) {
    return 'EARNED • $target (FR)';
  }

  @override
  String get completed => 'COMPLETED (FR)';

  @override
  String get locked => 'LOCKED (FR)';

  @override
  String get inProgress => 'IN PROGRESS (FR)';

  @override
  String get preview => 'Preview (FR)';

  @override
  String get share => 'Share (FR)';

  @override
  String get download => 'Download (FR)';

  @override
  String get shareSuccess =>
      'Certificate is being prepared for sharing... 📄 (FR)';

  @override
  String get downloadSuccess =>
      'Certificate is downloading in high quality... 🖼️ (FR)';

  @override
  String get biologicalTarget => 'UPCOMING BIOLOGICAL TARGET (FR)';

  @override
  String get suppressUrge => 'SUPPRESS URGE (FR)';

  @override
  String get totalSavingsEarned => 'TOTAL SAVINGS EARNED (FR)';

  @override
  String get totalNotSmoked => 'TOTAL CIGARETTES NOT SMOKED (FR)';

  @override
  String get totalNotSmokedSub => 'Not Smoked (FR)';

  @override
  String get savingsEarned => 'SAVINGS EARNED (FR)';

  @override
  String get shareAchievement => 'SHARE ACHIEVEMENT (FR)';

  @override
  String achievementShared(String title) {
    return '$title achievement shared (FR)';
  }

  @override
  String get target => 'Target (FR)';

  @override
  String get cancel => 'Cancel (FR)';

  @override
  String get update => 'Update (FR)';

  @override
  String get save => 'Save (FR)';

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
