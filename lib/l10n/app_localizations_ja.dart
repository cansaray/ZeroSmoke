// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Nefes+';

  @override
  String get appBrandName => 'Nefes+';

  @override
  String get appSlogan => '煙を手放し、あなた本来の色を見つけよう。';

  @override
  String get appSloganSub => '自由と新しい呼吸への旅';

  @override
  String get onboardingTitle => '新しい始まり';

  @override
  String get onboardingSubtitle =>
      '自由への旅において、一息ごとに強いあなたをサポートします。無限の可能性に満ちた健康的で長い人生への第一歩を踏み出しましょう。';

  @override
  String get quitDateLabel => '禁煙開始日';

  @override
  String get dailyConsumptionLabel => '1日の喫煙本数';

  @override
  String get packSizeLabel => '1箱の本数';

  @override
  String get packPriceLabel => '1箱の価格';

  @override
  String get minutesPerCigaretteLabel => '1本あたりの時間';

  @override
  String get startJourneyButton => '旅を始める';

  @override
  String get settingsTitle => '一般設定';

  @override
  String get languageLabel => '言語';

  @override
  String get fontLabel => 'フォント';

  @override
  String get navPanel => 'パネル';

  @override
  String get navHealth => '健康';

  @override
  String get onboardingQuitDateHint => 'この意義深い旅を始めたのはいつですか？';

  @override
  String get onboardingConsumptionHint => '1日に平均何本タバコを吸っていましたか？';

  @override
  String get onboardingPackSizeHint => '1箱に何本入っていますか？';

  @override
  String get onboardingYearsHint => '何年間タバコを吸っていましたか？';

  @override
  String get onboardingPriceHint => '1箱の現在の価格はおくらですか？';

  @override
  String get navStats => '統計';

  @override
  String get navAchievements => '実績';

  @override
  String get navSettings => '設定';

  @override
  String get tourTitle => 'インタラクティブツアー';

  @override
  String get tourSubtitle => 'アプリの機能を探索するためにクイックツアーを行いますか？';

  @override
  String get tourStart => 'ツアーを開始';

  @override
  String get tourSkip => 'スキップ';

  @override
  String get onboardingSectionStrategy => '戦略';

  @override
  String get onboardingSectionMetrics => '消費指標';

  @override
  String get onboardingSectionEconomics => '経済';

  @override
  String get onboardingSectionReward => 'ご褒美システム（夢の宝箱）';

  @override
  String get yearsSmokedLabel => '喫煙年数（年）';

  @override
  String get dreamGoalLabel => 'あなたの目標（例: iPhone 16）';

  @override
  String get dreamCostLabel => '目標価格 (円)';

  @override
  String get requiredField => '必須';

  @override
  String dashboardTotalVolume(String days) {
    return '総ボリューム: $days日';
  }

  @override
  String get dashboardBiologicalRecovery => '生物学的回復';

  @override
  String get showcaseSettings => 'ここからアプリの設定を管理できます。';

  @override
  String get showcaseStreak => '禁煙時間をリアルタイムで追跡できます。';

  @override
  String get showcaseUrge => '吸いたくなったときはこのボタンを押してサポートを受けましょう。';

  @override
  String get streakTitle => '継続期間';

  @override
  String get yearUnit => '年';

  @override
  String get monthUnit => 'ヶ月';

  @override
  String get weekUnit => '週';

  @override
  String get dayUnit => '日';

  @override
  String get hourShort => '時間';

  @override
  String get minuteShort => '分';

  @override
  String get secondShort => '秒';

  @override
  String get deficitTitle => '過去の収支';

  @override
  String get burntMoney => '消費した金額';

  @override
  String get savingsTitle => '節約できた金額';

  @override
  String get errorPrefix => 'エラー';

  @override
  String get dreamGoalDefault => 'Apple Watch';

  @override
  String errorSavingData(String error) {
    return 'データの保存中にエラーが発生しました: $error';
  }

  @override
  String get healthBloodPressure => '血圧';

  @override
  String get healthOxygenLevel => '酸素レベル';

  @override
  String get healthTasteSmell => '味覚と嗅覚';

  @override
  String get healthLungCapacity => '肺活用量';

  @override
  String get achievementsTitle => '実績';

  @override
  String daysCount(String count) {
    return '$count日';
  }

  @override
  String get achievement_title_first_day => '最初の一歩';

  @override
  String get achievement_desc_first_day => '最初の24時間タバコなしで過ごしました！';

  @override
  String get achievement_title_three_days => '決意';

  @override
  String get achievement_desc_three_days => '3日間達成。体が酸素に慣れてきています。';

  @override
  String get achievement_title_one_week => '発芽';

  @override
  String get achievement_desc_one_week => 'まる1週間！意志の力が根付き始めました。';

  @override
  String get achievement_title_one_month => '鋼の意志';

  @override
  String get achievement_desc_one_month => '1ヶ月間無煙です。あなたの精神力は素晴らしいです。';

  @override
  String get achievement_title_two_months => '呼吸の自由';

  @override
  String get achievement_desc_two_months => '2ヶ月！肺活用量が大幅に向上しました。';

  @override
  String get achievement_title_three_months => '精神的変容';

  @override
  String get achievement_desc_three_months => '3ヶ月！自己投資と精神的明晰さが最高の状態です。';

  @override
  String get achievement_title_six_months => '中間地点';

  @override
  String get achievement_desc_six_months => '6ヶ月！喫煙はすでに遠い思い出です。';

  @override
  String get achievement_title_nine_months => '再生';

  @override
  String get achievement_desc_nine_months => '9ヶ月！体がほぼ完全に再生されました。';

  @override
  String get achievement_title_one_year => '黄金の1年';

  @override
  String get achievement_desc_one_year => '丸1年！人生の新しいページを開きました。';

  @override
  String get achievement_title_two_years => '意志のマスター';

  @override
  String get achievement_desc_two_years => '2年！揺るぎない規律を築き上げました。';

  @override
  String get achievement_title_three_years => '可能性の開花';

  @override
  String get achievement_desc_three_years => '3年！自分の限界を超えて新しいステージへ。';

  @override
  String get achievement_title_five_years => '生涯の自由';

  @override
  String get achievement_desc_five_years => '5年！リスクは非喫煙者とほぼ同じレベルに下がりました。';

  @override
  String get achievement_title_ten_years => 'レジェンド';

  @override
  String get achievement_desc_ten_years => '10年！あなたはこの戦いの伝説です。';

  @override
  String get achievement_title_fifteen_years => '揺るぎない遺産';

  @override
  String get achievement_desc_fifteen_years => '15年！あなたの成功は永遠のインスピレーションです。';

  @override
  String get login => 'ログイン';

  @override
  String get signUp => '新規登録';

  @override
  String get welcomeBackSubtitle => 'おかえりなさい。アカウントにログインしてください';

  @override
  String get signUpSubtitle => 'Nefes+に参加するためのアカウントを作成';

  @override
  String get emailHint => 'ユーザー名 / メールアドレス';

  @override
  String get passwordHint => 'パスワード';

  @override
  String get rememberMe => 'ログイン状態を保持';

  @override
  String get orContinueWith => 'または以下で継続';

  @override
  String get signInWithGoogle => 'Googleでサインイン';

  @override
  String get dontHaveAccount => 'アカウントをお持ちでないですか？ ';

  @override
  String get alreadyHaveAccount => 'すでにアカウントをお持ちですか？ ';

  @override
  String get signupText => '新規登録';

  @override
  String get createdBy => 'Nefes+によって作成';

  @override
  String get motivationOptionHealth => '健康';

  @override
  String get motivationOptionSavings => '節約・貯金';

  @override
  String get motivationOptionFamily => '家族・大切な人';

  @override
  String get motivationOptionPerformance => 'スポーツ・パフォーマンス';

  @override
  String get crisisOptionMorningCoffee => '朝のコーヒー';

  @override
  String get crisisOptionAfterMeal => '食後';

  @override
  String get crisisOptionWorkStress => '仕事のストレス';

  @override
  String get crisisOptionNight => '夜のひととき';

  @override
  String get onboardingStep1Title => '煙を払い、人生を発見しよう';

  @override
  String get onboardingStep1Desc => 'より強い自分への第一歩を踏み出そう。自由への道であなたの可能性を解き放ちましょう。';

  @override
  String get onboardingStep2Title => '個人情報と禁煙開始日';

  @override
  String get onboardingStep3Title => '毎日の喫煙状況';

  @override
  String get onboardingStep4Title => '経済的数値と履歴';

  @override
  String get onboardingStep5Title => '主なモチベーション';

  @override
  String get onboardingStep5Desc => 'この決断を最も後押しした理由を選択してください：';

  @override
  String get onboardingStep6Title => '最も吸いたくなる時間帯';

  @override
  String get onboardingStep6Desc => '喫煙欲求が最も強くなる瞬間を選択してください：';

  @override
  String get nameHint => '例: 山田 太郎';

  @override
  String get nameLabel => 'お名前';

  @override
  String get cigarettesPerDayHint => '20';

  @override
  String get cigarettesPerDayLabel => '1日に何本タバコを吸っていましたか？';

  @override
  String get packPriceLabel2 => '現在の1箱の価格 (円)';

  @override
  String get yearsSmokedLabel2 => '何年間タバコを吸っていましたか？';

  @override
  String get datePickerLabel => '禁煙開始日時';

  @override
  String get selectDate => '日付を選択';

  @override
  String get buttonContinue => '次へ';

  @override
  String get buttonGetStarted => '旅を始める';

  @override
  String get certificatesTitle => 'マイ認定証';

  @override
  String get searchCertificateHint => '認定証や日数で検索...';

  @override
  String get filterAll => 'すべて';

  @override
  String get filterEarned => '獲得済み';

  @override
  String get filterLocked => 'ロック中';

  @override
  String get certificateNotFound => '認定証が見つかりません';

  @override
  String certificateNotFoundQuery(String query) {
    return '「$query」に一致する認定証はありません。';
  }

  @override
  String get certificateNotFoundFilter => '選択したカテゴリに表示できる認定証はありません。';

  @override
  String get clearFilters => 'フィルターを解除';

  @override
  String targetTime(String target, int percent) {
    return '目標: $target • $percent% 完了';
  }

  @override
  String earnedTime(String target) {
    return '獲得済み • $target';
  }

  @override
  String get completed => '完了';

  @override
  String get locked => 'ロック中';

  @override
  String get inProgress => '進行中';

  @override
  String get preview => 'プレビュー';

  @override
  String get share => '共有';

  @override
  String get download => 'ダウンロード';

  @override
  String get shareSuccess => '認定証の共有準備中... 📄';

  @override
  String get downloadSuccess => '高品質で認定証をダウンロード中... 🖼️';

  @override
  String get biologicalTarget => '次の生物学的目標';

  @override
  String get suppressUrge => '吸いたい欲求を抑える';

  @override
  String get totalSavingsEarned => '節約できた総額';

  @override
  String get totalNotSmoked => '吸わなかったタバコの総本数';

  @override
  String get totalNotSmokedSub => '吸わなかった本数';

  @override
  String get savingsEarned => '節約金額';

  @override
  String get shareAchievement => '実績を共有';

  @override
  String achievementShared(String title) {
    return '実績「$title」を共有しました';
  }

  @override
  String get target => '目標';

  @override
  String get cancel => 'キャンセル';

  @override
  String get update => '更新';

  @override
  String get save => '保存';

  @override
  String get financialSavingsCardTitle => '節約できた金額';

  @override
  String get cigarettesNotSmokedCardTitle => '吸わなかったタバコ';

  @override
  String get pieces => '本';

  @override
  String get upcomingBiologicalTarget => '次の生物学的目標';

  @override
  String get dreamChest => '夢の宝箱';

  @override
  String get cravingsSuppression => '吸いたい欲求を抑える';

  @override
  String get oneMinuteDeepBreathing => '1分間の深呼吸';

  @override
  String get start => 'スタート';

  @override
  String get days => '日';

  @override
  String get weeks => '週間';

  @override
  String get months => 'ヶ月';

  @override
  String get years => '年';

  @override
  String greetingMorning1(String userName) {
    return 'おはようございます、$userNameさん！今日も素晴らしい無煙の一日にしましょう。';
  }

  @override
  String greetingMorning2(String userName) {
    return 'おはようございます、$userNameさん！爽やかで健康的なスタートを。';
  }

  @override
  String greetingMorning3(String userName) {
    return '新しい日、新しい勝利です！その調子で頑張りましょう、$userNameさん。';
  }

  @override
  String greetingMorning4(String userName) {
    return 'おはようございます、$userNameさん。肺が綺麗な空気で感謝しています。';
  }

  @override
  String greetingNoon1(String userName) {
    return 'こんにちは、$userNameさん！素晴らしい調子です。';
  }

  @override
  String greetingNoon2(String userName) {
    return '一日の半分が過ぎました！強く持ち続けましょう、$userNameさん。';
  }

  @override
  String greetingNoon3(String userName) {
    return 'こんにちは、$userNameさん。一時間一時間が自由への前進です。';
  }

  @override
  String greetingNoon4(String userName) {
    return '今日も素晴らしい成果を出していますね、$userNameさん！';
  }

  @override
  String greetingEvening1(String userName) {
    return 'こんばんは、$userNameさん！また一日成功を重ねましたね。';
  }

  @override
  String greetingEvening2(String userName) {
    return '一日が終わろうとしています。無煙を保てて素晴らしいです、$userNameさん。';
  }

  @override
  String greetingEvening3(String userName) {
    return 'こんばんは、$userNameさん。ゆっくり休んで前進を祝いましょう。';
  }

  @override
  String greetingEvening4(String userName) {
    return '今日も一日乗り越えましたね、$userNameさん。穏やかな夜をお過ごしください。';
  }

  @override
  String greetingNight1(String userName) {
    return 'おやすみなさい、$userNameさん！ぐっすり眠って明日も元気に。';
  }

  @override
  String greetingNight2(String userName) {
    return 'また一日、煙のない日を終えました。おやすみなさい、$userNameさん。';
  }

  @override
  String greetingNight3(String userName) {
    return 'ゆっくりお休みください、$userNameさん。睡眠中に体が回復しています。';
  }

  @override
  String greetingNight4(String userName) {
    return '良い夢を、$userNameさん。明日はまた新しい前進の一歩です。';
  }

  @override
  String greetingCrisisApproaching(String userName) {
    return '注意が必要な時間帯が近づいています、$userNameさん。お水を飲んで集中しましょう！ 🛡️';
  }

  @override
  String greetingWaterReminder(String userName) {
    return 'こんにちは、$userNameさん。身体をリフレッシュするためにお水を一杯飲みましたか？ 💧';
  }

  @override
  String greetingMorning(String userName) {
    return 'おはようございます、$userNameさん';
  }

  @override
  String greetingAfternoon(String userName) {
    return 'こんにちは、$userNameさん';
  }

  @override
  String greetingEvening(String userName) {
    return 'こんばんは、$userNameさん';
  }

  @override
  String greetingNight(String userName) {
    return '穏やかな夜をお過ごしください、$userNameさん';
  }

  @override
  String get greetingWelcome => 'ようこそ';

  @override
  String get setRewardTitle => '節約したお金で自分へのご褒美を設定しましょう';

  @override
  String get setRewardDesc => 'タップして目標を選択します。';

  @override
  String goalRemainingInfo(String amount, int percent) {
    return '残り: $amount ($percent% 完了)';
  }

  @override
  String goalReachedInfo(int percent) {
    return '目標達成！ 🎉 ($percent% 完了)';
  }

  @override
  String get aboutAppTitle => 'アプリについて';

  @override
  String get aboutTitle => 'Nefes+について';

  @override
  String get aboutDescription => 'Nefes+は、意志力を高め、健康と予算を守るための革新的なデジタルアシスタントです。';

  @override
  String get developerLabel => '開発者: Kadir Cansaray';

  @override
  String get developerEmailCopied => '開発者のメールアドレスをコピーしました 📧';

  @override
  String get allRightsReserved => '© 2026 Nefes+. All rights reserved.';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get profilePhotoUpdated => 'プロフィール写真を更新しました！ 🎉';

  @override
  String get selectProfilePhoto => 'プロフィール写真を選択';

  @override
  String get camera => 'カメラ';

  @override
  String get gallery => 'ギャラリー';

  @override
  String get premiumMember => 'プレミアム会員';

  @override
  String get changePassword => 'パスワード変更';

  @override
  String get secureSignOut => '安全にログアウト';

  @override
  String get criticalOperations => '重要操作';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get changePasswordTitle => 'パスワード変更';

  @override
  String get newPasswordHint => '新しいパスワード（6文字以上）';

  @override
  String get authReasonChangePassword => 'パスワードを変更するには認証してください';

  @override
  String get authReasonDeleteAccount => 'アカウントを削除するには認証してください';

  @override
  String get deleteAccountTitle => 'アカウント削除';

  @override
  String get deleteAccountConfirmation =>
      'アカウントとすべてのデータを削除してもよろしいですか？この操作は取り消せません。';

  @override
  String get deleteAccountConfirmButton => 'アカウントを削除';

  @override
  String get passwordUpdateSuccess => 'パスワードが正常に更新されました';

  @override
  String get quitInfoTitle => '禁煙の詳細設定';

  @override
  String get habitAndHistory => '習慣と履歴';

  @override
  String get quitTimeLabel => '禁煙開始日時';

  @override
  String get dailySmokedLabel => '1日の喫煙本数';

  @override
  String get packSizeInPackLabel => '1箱の本数';

  @override
  String get yearsSmokedLabelFull => '喫煙年数（年）';

  @override
  String get financialSettings => '財務設定';

  @override
  String get currencyLabel => '通貨';

  @override
  String get currentPackPriceLabel => '現在のタバコ1箱の価格';

  @override
  String get financialNote => '💡 更新された価格は本日の節約額の計算から反映されます。';

  @override
  String get timePerCigaretteLabel => '1本あたりの喫煙時間（分）';

  @override
  String get psychologyAndStrategy => '心理と戦略';

  @override
  String get criticalCrisisHoursLabel => '最も辛い時間帯';

  @override
  String get primaryMotivationsLabel => '主な禁煙の動機';

  @override
  String get personalVictoryNoteLabel => '自分への誓いメモ';

  @override
  String get personalVictoryNoteHint => '自分への誓いをここに記入してください...';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get savedSuccess => '保存しました！';

  @override
  String get infoUpdatedSuccess => '情報が正常に更新されました！ 🎉';

  @override
  String get invalidDateTitle => '無効な禁煙日';

  @override
  String get invalidDateBody => '禁煙開始日時に未来の日付は設定できません。今日または過去の日付を選択してください。';

  @override
  String get invalidInputsTitle => '入力エラー';

  @override
  String get invalidInputsBody => '喫煙本数、1箱の本数、価格には正の数値を入力してください。';

  @override
  String get ok => 'OK';

  @override
  String get languageAndRegionSelection => '言語と地域';

  @override
  String get typographyFontTitle => 'フォント設定';

  @override
  String get typographyFontLabel => 'フォント';

  @override
  String get notificationsAndAlerts => '通知とアラート';

  @override
  String get notificationsAndAlertsSub => 'リマインダーとモチベーションメッセージ';

  @override
  String get pushNotifications => 'プッシュ通知';

  @override
  String get pushNotificationsSub => '重要なマイルストーンで通知を受け取る';

  @override
  String get customScheduleTitle => 'カスタムスケジュール';

  @override
  String get customScheduleSub => '指定した時間にサポートメッセージを受け取る';

  @override
  String get languageAndRegion => '言語と地域';

  @override
  String get preparingCertificateShare => '証明書画像を準備中... 🖼️';

  @override
  String get downloadingCertificate => '証明書をダウンロード中... 💾';

  @override
  String certificateSaved(String path) {
    return '証明書を保存しました: $path 🖼️';
  }

  @override
  String get shareAction => '共有';

  @override
  String get oneHour => '1時間';

  @override
  String daysCompleted(String days) {
    return '$days日 達成';
  }

  @override
  String targetDays(String days) {
    return '目標: $days日';
  }

  @override
  String get rankPureBreath => 'ピュア・ブレス';

  @override
  String get rankSteelWill => '鋼の意志';

  @override
  String get goBack => '戻る';

  @override
  String get dashboardSmokeFreeTime => 'SMOKE-FREE TIME';

  @override
  String get dashboardLifeGained => 'LIFE GAINED';

  @override
  String get dashboardNotSmoked => 'CIGARETTES NOT SMOKED';

  @override
  String get dashboardTotalSavings => 'TOTAL SAVINGS';

  @override
  String get dashboardCleanBreath => 'CLEAN BREATH';

  @override
  String get dashboardCurrentRank => 'CURRENT RANK';

  @override
  String get dashboardWillpowerStreak => 'WILLPOWER STREAK';

  @override
  String get dashboardHealthPurification => 'HEALTH DETOX';

  @override
  String get dashboardEarningPower => 'INVESTMENT POWER';

  @override
  String get dashboardSelectMood => 'SELECT MOOD';

  @override
  String get waterAdd => 'ADD WATER';

  @override
  String get waterSubtract => 'SUBTRACT WATER';

  @override
  String get waterSettings => 'WATER SETTINGS';

  @override
  String get waterDailyTarget => 'Daily Water Goal';

  @override
  String get waterPeriodicReminder => 'Periodic Water Reminder';

  @override
  String get waterGoalCheckReminder => 'End-of-Day Goal Check';

  @override
  String waterAddedMessage(int amount) {
    return '💧 $amount ml water added';
  }

  @override
  String waterSubtractedMessage(int amount) {
    return '💧 $amount ml water subtracted';
  }
}
