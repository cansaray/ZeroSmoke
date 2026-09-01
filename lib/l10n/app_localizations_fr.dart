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
}
