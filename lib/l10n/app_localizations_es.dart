// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'ZeroSmoke';

  @override
  String get onboardingTitle => 'Un nuevo comienzo';

  @override
  String get onboardingSubtitle =>
      'Da el primer paso para proteger la naturaleza y tu salud.';

  @override
  String get quitDateLabel => '¿Cuándo dejaste de fumar? (Fecha y hora)';

  @override
  String get dailyConsumptionLabel => '¿Cuántos cigarrillos al día fumabas?';

  @override
  String get packSizeLabel => '¿Cuántos cigarrillos hay en un paquete?';

  @override
  String get packPriceLabel => '¿Cuánto cuesta un paquete de cigarrillos?';

  @override
  String get minutesPerCigaretteLabel =>
      '¿Cuánto tiempo se tarda en fumar un cigarrillo? (minutos)';

  @override
  String get startJourneyButton => 'Comenzar el viaje';

  @override
  String get settingsTitle => 'Ajustes generales';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get fontLabel => 'Fuente';

  @override
  String get navPanel => 'PANEL';

  @override
  String get navHealth => 'Salud';

  @override
  String get onboardingQuitDateHint =>
      '¿Cuándo exactamente comenzaste este viaje tan significativo?';

  @override
  String get onboardingConsumptionHint =>
      '¿Cuántos cigarrillos fumabas en promedio por día?';

  @override
  String get onboardingPackSizeHint =>
      '¿Cuántos cigarrillos hay en el paquete?';

  @override
  String get onboardingYearsHint => '¿Cuántos años llevas fumando?';

  @override
  String get onboardingPriceHint => '¿Cuál es el precio actual de un paquete?';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navAchievements => 'Logros';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get tourTitle => 'TOUR INTERACTIVO';

  @override
  String get tourSubtitle =>
      '¿Hacemos un recorrido rápido para explorar la app?';

  @override
  String get tourStart => 'INICIAR TOUR';

  @override
  String get tourSkip => 'OMITIR';

  @override
  String get onboardingSectionStrategy => 'ESTRATEGIA';

  @override
  String get onboardingSectionMetrics => 'MÉTRICAS DE CONSUMO';

  @override
  String get onboardingSectionEconomics => 'ECONOMÍA';

  @override
  String get onboardingSectionReward =>
      'SISTEMA DE RECOMPENSAS (COFRE DE SUEÑOS)';

  @override
  String get yearsSmokedLabel => 'Años fumados';

  @override
  String get dreamGoalLabel => 'Tu objetivo (ej. iPhone 16)';

  @override
  String get dreamCostLabel => 'Precio objetivo (\$)';

  @override
  String get requiredField => 'Obligatorio';

  @override
  String dashboardTotalVolume(String days) {
    return 'VOLUMEN TOTAL: $days DÍAS';
  }

  @override
  String get dashboardBiologicalRecovery => 'RECUPERACIÓN BIOLÓGICA';

  @override
  String get showcaseSettings =>
      'Gestiona la configuración de la aplicación desde aquí.';

  @override
  String get showcaseStreak => 'Sigue tu tiempo sin fumar al instante.';

  @override
  String get showcaseUrge =>
      'Presiona este botón para recibir apoyo cuando tengas ganas de fumar.';

  @override
  String get streakTitle => 'DURACIÓN DE LA RACHA';

  @override
  String get yearUnit => 'AÑO';

  @override
  String get monthUnit => 'MES';

  @override
  String get weekUnit => 'SEM';

  @override
  String get dayUnit => 'DÍA';

  @override
  String get hourShort => 'h';

  @override
  String get minuteShort => 'm';

  @override
  String get secondShort => 's';

  @override
  String get deficitTitle => 'BALANCE HISTÓRICO';

  @override
  String get burntMoney => 'DINERO QUEMADO';

  @override
  String get savingsTitle => 'GANANCIA FINANCIERA';

  @override
  String get errorPrefix => 'Error';

  @override
  String get dreamGoalDefault => 'Apple Watch';

  @override
  String errorSavingData(String error) {
    return 'Error al guardar los datos: $error';
  }

  @override
  String get healthBloodPressure => 'Presión arterial';

  @override
  String get healthOxygenLevel => 'Nivel de oxígeno';

  @override
  String get healthTasteSmell => 'Gusto y olfato';

  @override
  String get healthLungCapacity => 'Capacidad pulmonar';

  @override
  String get achievementsTitle => 'Logros';

  @override
  String daysCount(String count) {
    return '$count Días';
  }

  @override
  String get achievement_title_first_day => 'Primer Paso';

  @override
  String get achievement_desc_first_day => '¡Primeras 24 horas sin fumar!';

  @override
  String get achievement_title_three_days => 'Decidido';

  @override
  String get achievement_desc_three_days =>
      'Llevas 3 días limpio. Tu cuerpo se está acostumbrando al oxígeno.';

  @override
  String get achievement_title_one_week => 'Brotando';

  @override
  String get achievement_desc_one_week =>
      '¡Una semana completa! Tu árbol ahora es un retoño.';

  @override
  String get achievement_title_one_month => 'Voluntad de Hierro';

  @override
  String get achievement_desc_one_month =>
      'No has fumado durante un mes. Tus ahorros son impresionantes.';

  @override
  String get achievement_title_two_months => 'Libertad de Respirar';

  @override
  String get achievement_desc_two_months =>
      '¡2 meses! Tu capacidad pulmonar ha aumentado significativamente.';

  @override
  String get achievement_title_three_months => 'Amigo de la Naturaleza';

  @override
  String get achievement_desc_three_months =>
      '¡3 meses! Tu contribución al medio ambiente y a tu salud está en un gran punto.';

  @override
  String get achievement_title_six_months => 'A Medio Camino';

  @override
  String get achievement_desc_six_months =>
      '¡6 meses! Fumar es ahora un recuerdo lejano para ti.';

  @override
  String get achievement_title_nine_months => 'Regeneración';

  @override
  String get achievement_desc_nine_months =>
      '¡9 meses! Tu cuerpo se ha renovado casi por completo.';

  @override
  String get achievement_title_one_year => 'Año Dorado';

  @override
  String get achievement_desc_one_year =>
      '¡Un año completo! Has abierto una página completamente nueva en tu vida.';

  @override
  String get achievement_title_two_years => 'Maestro Forestal';

  @override
  String get achievement_desc_two_years =>
      '¡2 años! Prácticamente has hecho crecer un pequeño bosque.';

  @override
  String get achievement_title_three_years => 'Protector de la Naturaleza';

  @override
  String get achievement_desc_three_years =>
      '¡3 años! Tu respiración nunca ha sido tan fresca.';

  @override
  String get achievement_title_five_years => 'Libertad de por Vida';

  @override
  String get achievement_desc_five_years =>
      '¡5 años! Tus riesgos ahora son casi los mismos que los de los no fumadores.';

  @override
  String get achievement_title_ten_years => 'Leyenda';

  @override
  String get achievement_desc_ten_years =>
      '¡10 años! Ahora eres una leyenda de esta lucha.';

  @override
  String get achievement_title_fifteen_years => 'Bosque Inmortal';

  @override
  String get achievement_desc_fifteen_years =>
      '¡15 años! El bosque que creaste será un ejemplo para todas las generaciones.';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get signUp => 'Crear cuenta';

  @override
  String get welcomeBackSubtitle =>
      'Bienvenido de nuevo, por favor inicia sesión en tu cuenta';

  @override
  String get signUpSubtitle => 'Crea una nueva cuenta para unirte a ZeroSmoke';

  @override
  String get emailHint => 'Nombre de usuario / Correo electrónico';

  @override
  String get passwordHint => 'Contraseña';

  @override
  String get rememberMe => 'Recuérdame';

  @override
  String get orContinueWith => 'o continuar con';

  @override
  String get signInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get dontHaveAccount => '¿No tienes una cuenta? ';

  @override
  String get alreadyHaveAccount => '¿Ya tienes una cuenta? ';

  @override
  String get signupText => 'Registrarse';

  @override
  String get createdBy => 'Creado por ZeroSmoke';

  @override
  String get motivationOptionHealth => 'Health (ES)';

  @override
  String get motivationOptionSavings => 'Savings (ES)';

  @override
  String get motivationOptionFamily => 'Family & Loved Ones (ES)';

  @override
  String get motivationOptionPerformance => 'Sports / Performance (ES)';

  @override
  String get crisisOptionMorningCoffee => 'Morning Coffee (ES)';

  @override
  String get crisisOptionAfterMeal => 'After Meal (ES)';

  @override
  String get crisisOptionWorkStress => 'Work Stress (ES)';

  @override
  String get crisisOptionNight => 'Night (ES)';

  @override
  String get onboardingStep1Title => 'Clear the Smoke, Discover Life (ES)';

  @override
  String get onboardingStep1Desc =>
      'Take your first step for a stronger you. Unlock your potential on this path to freedom. (ES)';

  @override
  String get onboardingStep2Title => 'Personal Info & Quit Date (ES)';

  @override
  String get onboardingStep3Title => 'Daily Consumption Details (ES)';

  @override
  String get onboardingStep4Title => 'Economic Values & History (ES)';

  @override
  String get onboardingStep5Title => 'Your Main Motivation (ES)';

  @override
  String get onboardingStep5Desc =>
      'Select the reason that most encouraged you to make this decision: (ES)';

  @override
  String get onboardingStep6Title => 'Your Critical Crisis Hour (ES)';

  @override
  String get onboardingStep6Desc =>
      'Select the moment when your urge to smoke is most intense: (ES)';

  @override
  String get nameHint => 'e.g. Kadir Can (ES)';

  @override
  String get nameLabel => 'Your First and Last Name (ES)';

  @override
  String get cigarettesPerDayHint => '20 (ES)';

  @override
  String get cigarettesPerDayLabel =>
      'How many cigarettes did you smoke a day? (ES)';

  @override
  String get packPriceLabel2 => 'Current pack price (ES)';

  @override
  String get yearsSmokedLabel2 => 'How many years have you been smoking? (ES)';

  @override
  String get datePickerLabel => 'Quit Date and Time (ES)';

  @override
  String get selectDate => 'Select Date (ES)';

  @override
  String get buttonContinue => 'Continue (ES)';

  @override
  String get buttonGetStarted => 'Get Started (ES)';

  @override
  String get certificatesTitle => 'MY CERTIFICATES (ES)';

  @override
  String get searchCertificateHint => 'Search certificate or day... (ES)';

  @override
  String get filterAll => 'All (ES)';

  @override
  String get filterEarned => 'Earned (ES)';

  @override
  String get filterLocked => 'Locked (ES)';

  @override
  String get certificateNotFound => 'Certificate Not Found (ES)';

  @override
  String certificateNotFoundQuery(String query) {
    return 'No certificate found for \'$query\'. (ES)';
  }

  @override
  String get certificateNotFoundFilter =>
      'No certificate to show in the selected filter category. (ES)';

  @override
  String get clearFilters => 'Clear Filters (ES)';

  @override
  String targetTime(String target, int percent) {
    return 'Target: $target • $percent% Completed (ES)';
  }

  @override
  String earnedTime(String target) {
    return 'EARNED • $target (ES)';
  }

  @override
  String get completed => 'COMPLETED (ES)';

  @override
  String get locked => 'LOCKED (ES)';

  @override
  String get inProgress => 'IN PROGRESS (ES)';

  @override
  String get preview => 'Preview (ES)';

  @override
  String get share => 'Share (ES)';

  @override
  String get download => 'Download (ES)';

  @override
  String get shareSuccess =>
      'Certificate is being prepared for sharing... 📄 (ES)';

  @override
  String get downloadSuccess =>
      'Certificate is downloading in high quality... 🖼️ (ES)';

  @override
  String get biologicalTarget => 'UPCOMING BIOLOGICAL TARGET (ES)';

  @override
  String get suppressUrge => 'SUPPRESS URGE (ES)';

  @override
  String get totalSavingsEarned => 'TOTAL SAVINGS EARNED (ES)';

  @override
  String get totalNotSmoked => 'TOTAL CIGARETTES NOT SMOKED (ES)';

  @override
  String get totalNotSmokedSub => 'Not Smoked (ES)';

  @override
  String get savingsEarned => 'SAVINGS EARNED (ES)';

  @override
  String get shareAchievement => 'SHARE ACHIEVEMENT (ES)';

  @override
  String achievementShared(String title) {
    return '$title achievement shared (ES)';
  }

  @override
  String get target => 'Target (ES)';

  @override
  String get cancel => 'Cancel (ES)';

  @override
  String get update => 'Update (ES)';

  @override
  String get save => 'Save (ES)';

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
