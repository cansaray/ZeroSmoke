// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Дыхание+';

  @override
  String get appBrandName => 'Дыхание+';

  @override
  String get appSlogan => 'БРОСЬ ДЫМ,';

  @override
  String get appSloganSub => 'ДЫШИ СВОБОДНО.';

  @override
  String get onboardingTitle => 'Новое начало';

  @override
  String get onboardingSubtitle =>
      'Мы здесь ради вашего здоровья и свободы с каждым вдохом. Сделайте первый шаг к долгой и здоровой жизни.';

  @override
  String get quitDateLabel => 'Дата отказа';

  @override
  String get dailyConsumptionLabel => 'Дневное потребление';

  @override
  String get packSizeLabel => 'Размер пачки';

  @override
  String get packPriceLabel => 'Цена пачки';

  @override
  String get minutesPerCigaretteLabel => 'Время на одну сигарету';

  @override
  String get startJourneyButton => 'Начать путь';

  @override
  String get settingsTitle => 'Общие настройки';

  @override
  String get languageLabel => 'Язык';

  @override
  String get fontLabel => 'Шрифт';

  @override
  String get navPanel => 'ПАНЕЛЬ';

  @override
  String get navHealth => 'ЗДОРОВЬЕ';

  @override
  String get onboardingQuitDateHint =>
      'Когда именно вы начали этот важный путь?';

  @override
  String get onboardingConsumptionHint =>
      'Сколько сигарет вы выкуривали в среднем за день?';

  @override
  String get onboardingPackSizeHint => 'Сколько сигарет в пачке?';

  @override
  String get onboardingYearsHint => 'Сколько лет вы курите?';

  @override
  String get onboardingPriceHint => 'Какова текущая цена пачки?';

  @override
  String get navStats => 'СТАТИСТИКА';

  @override
  String get navAchievements => 'ДОСТИЖЕНИЯ';

  @override
  String get navSettings => 'НАСТРОЙКИ';

  @override
  String get tourTitle => 'ИНТЕРАКТИВНЫЙ ТУР';

  @override
  String get tourSubtitle => 'Хотите пройти короткий тур по приложению?';

  @override
  String get tourStart => 'НАЧАТЬ ТУР';

  @override
  String get tourSkip => 'ПРОПУСТИТЬ';

  @override
  String get onboardingSectionStrategy => 'СТРАТЕГИЯ';

  @override
  String get onboardingSectionMetrics => 'ПОКАЗАТЕЛИ ПОТРЕБЛЕНИЯ';

  @override
  String get onboardingSectionEconomics => 'ЭКОНОМИКА';

  @override
  String get onboardingSectionReward => 'СИСТЕМА НАГРАД (СУНДУК МЕЧТЫ)';

  @override
  String get yearsSmokedLabel => 'Стаж курения (Лет)';

  @override
  String get dreamGoalLabel => 'Ваша цель (напр. iPhone 16)';

  @override
  String get dreamCostLabel => 'Целевая цена (₽)';

  @override
  String get requiredField => 'Обязательно';

  @override
  String dashboardTotalVolume(String days) {
    return 'ОБЩИЙ ОБЪЕМ: $days ДНЕЙ';
  }

  @override
  String get dashboardBiologicalRecovery => 'БИОЛОГИЧЕСКОЕ ВОССТАНОВЛЕНИЕ';

  @override
  String get showcaseSettings => 'Управляйте настройками приложения отсюда.';

  @override
  String get showcaseStreak =>
      'Отслеживайте время без курения в режиме реального времени.';

  @override
  String get showcaseUrge =>
      'Нажмите эту кнопку для поддержки при возникновении желания закурить.';

  @override
  String get streakTitle => 'ДЛИТЕЛЬНОСТЬ СЕРИИ';

  @override
  String get yearUnit => 'ГОД';

  @override
  String get monthUnit => 'МЕСЯЦ';

  @override
  String get weekUnit => 'НЕД';

  @override
  String get dayUnit => 'ДЕНЬ';

  @override
  String get hourShort => 'ч';

  @override
  String get minuteShort => 'мин';

  @override
  String get secondShort => 'сек';

  @override
  String get deficitTitle => 'ИСТОРИЧЕСКИЙ БАЛАНС';

  @override
  String get burntMoney => 'СОЖЖЕННЫЕ ДЕНЬГИ';

  @override
  String get savingsTitle => 'ФИНАНСОВАЯ ВЫГОДА';

  @override
  String get errorPrefix => 'Ошибка';

  @override
  String get dreamGoalDefault => 'Apple Watch';

  @override
  String errorSavingData(String error) {
    return 'Ошибка при сохранении данных: $error';
  }

  @override
  String get healthBloodPressure => 'Кровяное давление';

  @override
  String get healthOxygenLevel => 'Уровень кислорода';

  @override
  String get healthTasteSmell => 'Вкус и обоняние';

  @override
  String get healthLungCapacity => 'Емкость легких';

  @override
  String get achievementsTitle => 'Достижения';

  @override
  String daysCount(String count) {
    return '$count Дней';
  }

  @override
  String get achievement_title_first_day => 'Первый шаг';

  @override
  String get achievement_desc_first_day => 'Первые 24 часа без сигарет!';

  @override
  String get achievement_title_three_days => 'Решительность';

  @override
  String get achievement_desc_three_days =>
      'Вы не курите уже 3 дня. Организм привыкает к кислороду.';

  @override
  String get achievement_title_one_week => 'Первые ростки';

  @override
  String get achievement_desc_one_week =>
      'Целая неделя! Ваша сила воли пускает корни.';

  @override
  String get achievement_title_one_month => 'Железная воля';

  @override
  String get achievement_desc_one_month =>
      'Вы не курите месяц. Ваша ментальная сила впечатляет.';

  @override
  String get achievement_title_two_months => 'Свобода дыхания';

  @override
  String get achievement_desc_two_months =>
      '2 месяца! Емкость легких заметно увеличилась.';

  @override
  String get achievement_title_three_months => 'Ментальное перерождение';

  @override
  String get achievement_desc_three_months =>
      '3 месяца! Внутренняя ясность на высоком уровне.';

  @override
  String get achievement_title_six_months => 'Экватор';

  @override
  String get achievement_desc_six_months =>
      '6 месяцев! Курение осталось в далеком прошлом.';

  @override
  String get achievement_title_nine_months => 'Регенерация';

  @override
  String get achievement_desc_nine_months =>
      '9 месяцев! Организм практически полностью обновился.';

  @override
  String get achievement_title_one_year => 'Золотой год';

  @override
  String get achievement_desc_one_year =>
      'Целый год! Вы открыли чистую страницу своей жизни.';

  @override
  String get achievement_title_two_years => 'Мастер воли';

  @override
  String get achievement_desc_two_years =>
      '2 года! Вы выработали несокрушимую дисциплину.';

  @override
  String get achievement_title_three_years => 'Раскрытие потенциала';

  @override
  String get achievement_desc_three_years =>
      '3 года! Вы превзошли свои пределы.';

  @override
  String get achievement_title_five_years => 'Свобода на всю жизнь';

  @override
  String get achievement_desc_five_years =>
      '5 лет! Риски снизились до уровня некурящих.';

  @override
  String get achievement_title_ten_years => 'Легенда';

  @override
  String get achievement_desc_ten_years =>
      '10 лет! Вы стали легендой в этой борьбе.';

  @override
  String get achievement_title_fifteen_years => 'Нерушимое наследие';

  @override
  String get achievement_desc_fifteen_years =>
      '15 лет! Ваш успех вдохновляет поколения.';

  @override
  String get login => 'Войти';

  @override
  String get signUp => 'Регистрация';

  @override
  String get welcomeBackSubtitle => 'С возвращением, войдите в свой аккаунт';

  @override
  String get signUpSubtitle =>
      'Создайте аккаунт, чтобы присоединиться к Nefes+';

  @override
  String get emailHint => 'Имя пользователя / Email';

  @override
  String get passwordHint => 'Пароль';

  @override
  String get rememberMe => 'Запомнить меня';

  @override
  String get orContinueWith => 'или продолжить через';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get dontHaveAccount => 'Нет аккаунта? ';

  @override
  String get alreadyHaveAccount => 'Уже есть аккаунт? ';

  @override
  String get signupText => 'Зарегистрироваться';

  @override
  String get createdBy => 'Создано Nefes+';

  @override
  String get motivationOptionHealth => 'Здоровье';

  @override
  String get motivationOptionSavings => 'Экономия';

  @override
  String get motivationOptionFamily => 'Семья и близкие';

  @override
  String get motivationOptionPerformance => 'Спорт / Достижения';

  @override
  String get crisisOptionMorningCoffee => 'Утренний кофе';

  @override
  String get crisisOptionAfterMeal => 'После еды';

  @override
  String get crisisOptionWorkStress => 'Рабочий стресс';

  @override
  String get crisisOptionNight => 'Ночная тишина';

  @override
  String get onboardingStep1Title => 'Развей дым, открой жизнь';

  @override
  String get onboardingStep1Desc =>
      'Сделай первый шаг к новому себе. Раскрой свой потенциал на пути к свободе.';

  @override
  String get onboardingStep2Title => 'Личные данные и дата отказа';

  @override
  String get onboardingStep3Title => 'Детали ежедневного потребления';

  @override
  String get onboardingStep4Title => 'Экономика и история';

  @override
  String get onboardingStep5Title => 'Главная мотивация';

  @override
  String get onboardingStep5Desc =>
      'Выбери причину, которая больше всего вдохновила тебя на это решение:';

  @override
  String get onboardingStep6Title => 'Критический час тяги';

  @override
  String get onboardingStep6Desc =>
      'Выбери момент, когда желание курить наиболее сильно:';

  @override
  String get nameHint => 'напр. Иван Иванов';

  @override
  String get nameLabel => 'Имя и фамилия';

  @override
  String get cigarettesPerDayHint => '20';

  @override
  String get cigarettesPerDayLabel => 'Сколько сигарет в день вы курили?';

  @override
  String get packPriceLabel2 => 'Текущая цена пачки (₽)';

  @override
  String get yearsSmokedLabel2 => 'Сколько лет вы курили?';

  @override
  String get datePickerLabel => 'Дата и время отказа';

  @override
  String get selectDate => 'Выбрать дату';

  @override
  String get buttonContinue => 'Далее';

  @override
  String get buttonGetStarted => 'Начать путь';

  @override
  String get certificatesTitle => 'МОИ СЕРТИФИКАТЫ';

  @override
  String get searchCertificateHint => 'Поиск сертификата или дня...';

  @override
  String get filterAll => 'Все';

  @override
  String get filterEarned => 'Полученные';

  @override
  String get filterLocked => 'Заблокированные';

  @override
  String get certificateNotFound => 'Сертификат не найден';

  @override
  String certificateNotFoundQuery(String query) {
    return 'Сертификат по запросу \'$query\' не найден.';
  }

  @override
  String get certificateNotFoundFilter =>
      'В выбранной категории нет сертификатов.';

  @override
  String get clearFilters => 'Очистить фильтры';

  @override
  String targetTime(String target, int percent) {
    return 'Цель: $target • $percent% Выполнено';
  }

  @override
  String earnedTime(String target) {
    return 'ПОЛУЧЕНО • $target';
  }

  @override
  String get completed => 'ВЫПОЛНЕНО';

  @override
  String get locked => 'ЗАБЛОКИРОВАНО';

  @override
  String get inProgress => 'В ПРОЦЕССЕ';

  @override
  String get preview => 'Просмотр';

  @override
  String get share => 'Поделиться';

  @override
  String get download => 'Скачать';

  @override
  String get shareSuccess => 'Подготовка сертификата для отправки... 📄';

  @override
  String get downloadSuccess =>
      'Скачивание сертификата в высоком качестве... 🖼️';

  @override
  String get biologicalTarget => 'БЛИЖАЙШАЯ БИОЛОГИЧЕСКАЯ ЦЕЛЬ';

  @override
  String get suppressUrge => 'ПОДАВИТЬ ТЯГУ';

  @override
  String get totalSavingsEarned => 'ОБЩАЯ СЭКОНОМЛЕННАЯ СУММА';

  @override
  String get totalNotSmoked => 'ВСЕГО НЕ ВЫКУРЕНО СИГАРЕТ';

  @override
  String get totalNotSmokedSub => 'Не выкурено';

  @override
  String get savingsEarned => 'Сэкономленные средства';

  @override
  String get shareAchievement => 'ПОДЕЛИТЬСЯ ДОСТИЖЕНИЕМ';

  @override
  String achievementShared(String title) {
    return 'Достижение $title отправлено';
  }

  @override
  String get target => 'Цель';

  @override
  String get cancel => 'Отмена';

  @override
  String get update => 'Обновить';

  @override
  String get save => 'Сохранить';

  @override
  String get financialSavingsCardTitle => 'ФИНАНСОВАЯ ВЫГОДА';

  @override
  String get cigarettesNotSmokedCardTitle => 'НЕ ВЫКУРЕНО СИГАРЕТ';

  @override
  String get pieces => 'Штук';

  @override
  String get upcomingBiologicalTarget => 'БЛИЖАЙШАЯ БИОЛОГИЧЕСКАЯ ЦЕЛЬ';

  @override
  String get dreamChest => 'СУНДУК МЕЧТЫ';

  @override
  String get cravingsSuppression => 'ПОДАВИТЬ ТЯГУ';

  @override
  String get oneMinuteDeepBreathing => '1 минута глубокого дыхания';

  @override
  String get start => 'Начать';

  @override
  String get days => 'Дней';

  @override
  String get weeks => 'Недель';

  @override
  String get months => 'Месяцев';

  @override
  String get years => 'Лет';

  @override
  String greetingMorning1(String userName) {
    return 'Доброе утро, $userName! Сделаем этот день отличным и без дыма.';
  }

  @override
  String greetingMorning2(String userName) {
    return 'Доброе утро, $userName! Начните день свежо и здорово.';
  }

  @override
  String greetingMorning3(String userName) {
    return 'Новый день, новая победа! Так держать, $userName.';
  }

  @override
  String greetingMorning4(String userName) {
    return 'Доброе утро, $userName; Ваши легкие благодарят Вас за чистый воздух.';
  }

  @override
  String greetingNoon1(String userName) {
    return 'Добрый день, $userName! Отличная работа.';
  }

  @override
  String greetingNoon2(String userName) {
    return 'Половина дня позади! Держитесь крепко, $userName.';
  }

  @override
  String greetingNoon3(String userName) {
    return 'Добрый день, $userName; каждый час приближает Вас к свободе.';
  }

  @override
  String greetingNoon4(String userName) {
    return 'Вы отлично справляетесь сегодня, $userName!';
  }

  @override
  String greetingEvening1(String userName) {
    return 'Добрый вечер, $userName! Еще один успешный день за плечами.';
  }

  @override
  String greetingEvening2(String userName) {
    return 'День подходит к концу. Отличная работа, $userName.';
  }

  @override
  String greetingEvening3(String userName) {
    return 'Добрый вечер, $userName; отдохните и отпразднуйте свой прогресс.';
  }

  @override
  String greetingEvening4(String userName) {
    return 'Вы победили сегодня, $userName. Спокойного вечера.';
  }

  @override
  String greetingNight1(String userName) {
    return 'Доброй ночи, $userName! Спите крепко и просыпайтесь сильнее.';
  }

  @override
  String greetingNight2(String userName) {
    return 'Еще один день без дыма. Доброй ночи, $userName.';
  }

  @override
  String greetingNight3(String userName) {
    return 'Отдыхайте, $userName. Ваш организм исцеляется во сне.';
  }

  @override
  String greetingNight4(String userName) {
    return 'Сладких снов, $userName. Завтра — новый шаг вперед.';
  }

  @override
  String greetingCrisisApproaching(String userName) {
    return 'Приближается критический час, $userName; выпейте стакан воды и соберитесь! 🛡️';
  }

  @override
  String greetingWaterReminder(String userName) {
    return 'Добрый день, $userName; вы выпили стакан воды для освежения организма? 💧';
  }

  @override
  String greetingMorning(String userName) {
    return 'Доброе утро, $userName';
  }

  @override
  String greetingAfternoon(String userName) {
    return 'Добрый день, $userName';
  }

  @override
  String greetingEvening(String userName) {
    return 'Добрый вечер, $userName';
  }

  @override
  String greetingNight(String userName) {
    return 'Доброй ночи, $userName';
  }

  @override
  String get greetingWelcome => 'Добро пожаловать';

  @override
  String get setRewardTitle => 'Установите награду за сэкономленные деньги';

  @override
  String get setRewardDesc => 'Нажмите, чтобы выбрать свою цель.';

  @override
  String goalRemainingInfo(String amount, int percent) {
    return 'Осталось: $amount ($percent% выполнено)';
  }

  @override
  String goalReachedInfo(int percent) {
    return 'Цель достигнута! 🎉 ($percent% выполнено)';
  }

  @override
  String get aboutAppTitle => 'О приложении';

  @override
  String get aboutTitle => 'О Nefes+';

  @override
  String get aboutDescription =>
      'Nefes+ — это инновационный цифровой помощник для укрепления силы воли, защиты здоровья и бюджета.';

  @override
  String get developerLabel => 'Разработчик: Kadir Cansaray';

  @override
  String get developerEmailCopied => 'Email разработчика скопирован 📧';

  @override
  String get allRightsReserved => '© 2026 Nefes+. Все права защищены.';

  @override
  String get profileTitle => 'ПРОФИЛЬ';

  @override
  String get profilePhotoUpdated => 'Фото профиля обновлено! 🎉';

  @override
  String get selectProfilePhoto => 'Выбрать фото профиля';

  @override
  String get camera => 'Камера';

  @override
  String get gallery => 'Галерея';

  @override
  String get premiumMember => 'PREMIUM ПОЛЬЗОВАТЕЛЬ';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get secureSignOut => 'Безопасный выход';

  @override
  String get criticalOperations => 'КРИТИЧЕСКИЕ ДЕЙСТВИЯ';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get changePasswordTitle => 'Сменить пароль';

  @override
  String get newPasswordHint => 'Новый пароль (мин. 6 символов)';

  @override
  String get authReasonChangePassword =>
      'Подтвердите личность для смены пароля';

  @override
  String get authReasonDeleteAccount =>
      'Подтвердите личность для удаления аккаунта';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт';

  @override
  String get deleteAccountConfirmation =>
      'Вы уверены, что хотите удалить аккаунт и все данные? Это действие необратимо.';

  @override
  String get deleteAccountConfirmButton => 'УДАЛИТЬ АККАУНТ';

  @override
  String get passwordUpdateSuccess => 'Ваш пароль успешно обновлен';

  @override
  String get quitInfoTitle => 'Мои данные отказа от курения';

  @override
  String get habitAndHistory => 'Привычка и история';

  @override
  String get quitTimeLabel => 'Дата и время отказа';

  @override
  String get dailySmokedLabel => 'Выкуривалось в день';

  @override
  String get packSizeInPackLabel => 'Сигарет в пачке';

  @override
  String get yearsSmokedLabelFull => 'Стаж курения (лет)';

  @override
  String get financialSettings => 'Финансовые настройки';

  @override
  String get currencyLabel => 'Валюта';

  @override
  String get currentPackPriceLabel => 'Текущая цена пачки';

  @override
  String get financialNote =>
      '💡 Обновленная цена пачки будет учитываться в расчете экономии с сегодняшнего дня.';

  @override
  String get timePerCigaretteLabel => 'Время на 1 сигарету (мин)';

  @override
  String get psychologyAndStrategy => 'Психология и стратегия';

  @override
  String get criticalCrisisHoursLabel => 'Критические часы тяги';

  @override
  String get primaryMotivationsLabel => 'Главные мотивации';

  @override
  String get personalVictoryNoteLabel => 'Личное обещание';

  @override
  String get personalVictoryNoteHint =>
      'Напишите здесь ваше обещание самому себе...';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get savedSuccess => 'Сохранено!';

  @override
  String get infoUpdatedSuccess => 'Ваша информация успешно обновлена! 🎉';

  @override
  String get invalidDateTitle => 'Неверная дата';

  @override
  String get invalidDateBody =>
      'Дата отказа не может быть в будущем. Выберите сегодняшнюю или прошедшую дату.';

  @override
  String get invalidInputsTitle => 'Ошибка ввода';

  @override
  String get invalidInputsBody =>
      'Количество, размер пачки и цена должны быть положительными числами.';

  @override
  String get ok => 'ОК';

  @override
  String get languageAndRegionSelection => 'ЯЗЫК И РЕГИОН';

  @override
  String get typographyFontTitle => 'ШРИФТ';

  @override
  String get typographyFontLabel => 'Шрифт интерфейса';

  @override
  String get notificationsAndAlerts => 'Уведомления и напоминания';

  @override
  String get notificationsAndAlertsSub =>
      'Напоминания и мотивирующие сообщения';

  @override
  String get pushNotifications => 'Push-уведомления';

  @override
  String get pushNotificationsSub =>
      'Получать уведомления о важных достижениях';

  @override
  String get customScheduleTitle => 'Персональное расписание';

  @override
  String get customScheduleSub =>
      'Получать сообщения поддержки в выбранное время';

  @override
  String get languageAndRegion => 'Язык и регион';

  @override
  String get preparingCertificateShare =>
      'Подготовка сертификата для отправки... 🖼️';

  @override
  String get downloadingCertificate => 'Загрузка сертификата... 💾';

  @override
  String certificateSaved(String path) {
    return 'Сертификат сохранен: $path 🖼️';
  }

  @override
  String get shareAction => 'ПОДЕЛИТЬСЯ';

  @override
  String get oneHour => '1 ЧАС';

  @override
  String daysCompleted(String days) {
    return '$days ДНЕЙ Пройдено';
  }

  @override
  String targetDays(String days) {
    return 'Цель: $days ДНЕЙ';
  }

  @override
  String get rankPureBreath => 'ЧИСТОЕ ДЫХАНИЕ';

  @override
  String get rankSteelWill => 'СТАЛЬНАЯ ВОЛЯ';

  @override
  String get goBack => 'Назад';

  @override
  String get dashboardSmokeFreeTime => 'БЕЗДЫМНОЕ ВРЕМЯ';

  @override
  String get dashboardLifeGained => 'ПРИБАВЛЕНИЕ К ЖИЗНИ';

  @override
  String get dashboardNotSmoked => 'НЕ ВЫКУРЕНО СИГАРЕТ';

  @override
  String get dashboardTotalSavings => 'ОБЩАЯ ЭКОНОМИЯ';

  @override
  String get dashboardCleanBreath => 'ЧИСТОЕ ДЫХАНИЕ';

  @override
  String get dashboardCurrentRank => 'ТЕКУЩИЙ РАНГ';

  @override
  String get dashboardWillpowerStreak => 'СЕРИЯ СИЛЫ ВОЛИ';

  @override
  String get dashboardHealthPurification => 'ОЧИЩЕНИЕ ОРГАНИЗМА';

  @override
  String get dashboardEarningPower => 'ИНВЕСТИЦИОННАЯ СИЛА';

  @override
  String get dashboardSelectMood => 'ВЫБЕРИТЕ НАСТРОЕНИЕ';

  @override
  String get waterAdd => 'ДОБАВИТЬ ВОДУ';

  @override
  String get waterSubtract => 'УМЕНЬШИТЬ ВОДУ';

  @override
  String get waterSettings => 'НАСТРОЙКИ ВОДЫ';

  @override
  String get waterDailyTarget => 'Дневная норма воды';

  @override
  String get waterPeriodicReminder => 'Периодическое напоминание о воде';

  @override
  String get waterGoalCheckReminder => 'Проверка цели в конце дня';

  @override
  String waterAddedMessage(int amount) {
    return '💧 Добавлено $amount мл воды';
  }

  @override
  String waterSubtractedMessage(int amount) {
    return '💧 Уменьшено $amount мл воды';
  }
}
