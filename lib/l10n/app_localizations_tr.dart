// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Nefes+';

  @override
  String get appBrandName => 'Nefes+';

  @override
  String get appSlogan => 'DUMANI BIRAK,';

  @override
  String get appSloganSub => 'ÖZGÜRCE NEFES AL.';

  @override
  String get onboardingTitle => 'Yeni Bir Başlangıç';

  @override
  String get onboardingSubtitle =>
      'Özgürlüğe giden bu yolda, her nefeste daha güçlü bir \'siz\' için buradayız. Sağlıklı, uzun ve sınırsız potansiyelinizle dolu yeni bir hayata ilk adımınızı atın.';

  @override
  String get quitDateLabel => 'Bırakma Tarihiniz';

  @override
  String get dailyConsumptionLabel => 'Günlük Tüketim';

  @override
  String get packSizeLabel => 'Paket Adedi';

  @override
  String get packPriceLabel => 'Paket Fiyatı';

  @override
  String get minutesPerCigaretteLabel => 'İçim Süresi';

  @override
  String get startJourneyButton => 'Yolculuğa Başla';

  @override
  String get settingsTitle => 'Genel Ayarlar';

  @override
  String get languageLabel => 'Dil';

  @override
  String get fontLabel => 'Yazı Tipi';

  @override
  String get navPanel => 'PANEL';

  @override
  String get navHealth => 'SAĞLIK';

  @override
  String get onboardingQuitDateHint =>
      'Bu anlamlı yolculuğa tam olarak ne zaman başladınız?';

  @override
  String get onboardingConsumptionHint =>
      'Günde ortalama kaç sigara tükettiğinizi yazar mısınız?';

  @override
  String get onboardingPackSizeHint => 'Pakette kaç adet sigara bulunuyor?';

  @override
  String get onboardingYearsHint =>
      'Kaç yıldır sigara kullandığınızı belirtebilir misiniz?';

  @override
  String get onboardingPriceHint => 'Bir paket sigaranın güncel fiyatı nedir?';

  @override
  String get navStats => 'İSTATİSTİK';

  @override
  String get navAchievements => 'BAŞARI';

  @override
  String get navSettings => 'AYAR';

  @override
  String get tourTitle => 'İNTERAKTİF TUR';

  @override
  String get tourSubtitle =>
      'Uygulamayı keşfetmek için kısa bir tura çıkalım mı?';

  @override
  String get tourStart => 'TURA BAŞLA';

  @override
  String get tourSkip => 'ATLA';

  @override
  String get onboardingSectionStrategy => 'STRATEJİ';

  @override
  String get onboardingSectionMetrics => 'TÜKETİM ÖLÇÜMLERİ';

  @override
  String get onboardingSectionEconomics => 'EKONOMİ';

  @override
  String get onboardingSectionReward => 'ÖDÜL SİSTEMİ (HAYAL SANDIĞI)';

  @override
  String get yearsSmokedLabel => 'Bağımlılık Süresi (Yıl)';

  @override
  String get dreamGoalLabel => 'Hayalin (Örn: iPhone 16)';

  @override
  String get dreamCostLabel => 'Hedef Fiyat (₺)';

  @override
  String get requiredField => 'Gerekli';

  @override
  String dashboardTotalVolume(String days) {
    return 'TOPLAM HACİM: $days GÜN';
  }

  @override
  String get dashboardBiologicalRecovery => 'BİYOLOJİK İYİLEŞME';

  @override
  String get showcaseSettings =>
      'Uygulama ayarlarını buradan yönetebilirsiniz.';

  @override
  String get showcaseStreak =>
      'Sigarasız geçen sürenizi anlık olarak takip edin.';

  @override
  String get showcaseUrge =>
      'Canın sigara istediğinde bu butona basarak destek alabilirsin.';

  @override
  String get streakTitle => 'SERİ SÜRESİ';

  @override
  String get yearUnit => 'YIL';

  @override
  String get monthUnit => 'AY';

  @override
  String get weekUnit => 'HF';

  @override
  String get dayUnit => 'GÜN';

  @override
  String get hourShort => 's';

  @override
  String get minuteShort => 'dk';

  @override
  String get secondShort => 'sn';

  @override
  String get deficitTitle => 'GEÇMİŞ BİLANÇO';

  @override
  String get burntMoney => 'YAKILAN PARA';

  @override
  String get savingsTitle => 'MADDİ KAZANÇ';

  @override
  String get errorPrefix => 'Hata';

  @override
  String get dreamGoalDefault => 'iPhone 16';

  @override
  String errorSavingData(String error) {
    return 'Veri kaydedilirken hata oluştu: $error';
  }

  @override
  String get healthBloodPressure => 'Kan Basıncı';

  @override
  String get healthOxygenLevel => 'Oksijen Seviyesi';

  @override
  String get healthTasteSmell => 'Tat ve Koku Duyusu';

  @override
  String get healthLungCapacity => 'Akciğer Kapasitesi';

  @override
  String get achievementsTitle => 'Başarımlar';

  @override
  String daysCount(String count) {
    return '$count Gün';
  }

  @override
  String get achievement_title_first_day => 'İlk Adım';

  @override
  String get achievement_desc_first_day => 'Sigarasız geçen ilk 24 saat!';

  @override
  String get achievement_title_three_days => 'Kararlı';

  @override
  String get achievement_desc_three_days =>
      '3 gündür temizsin. Vücudun oksijene alışıyor.';

  @override
  String get achievement_title_one_week => 'Filizlenme';

  @override
  String get achievement_desc_one_week =>
      'Tam 1 hafta! İraden artık kök salmaya başladı.';

  @override
  String get achievement_title_one_month => 'Demir İrade';

  @override
  String get achievement_desc_one_month =>
      '1 aydır içmiyorsun. Zihinsel gücün göz dolduruyor.';

  @override
  String get achievement_title_two_months => 'Nefes Özgürlüğü';

  @override
  String get achievement_desc_two_months =>
      '2 ay! Akciğer kapasiten belirgin şekilde arttı.';

  @override
  String get achievement_title_three_months => 'Zihinsel Dönüşüm';

  @override
  String get achievement_desc_three_months =>
      '3 ay! Kendine yaptığın yatırım ve zihinsel berraklığın harika bir noktada.';

  @override
  String get achievement_title_six_months => 'Yarı Yol';

  @override
  String get achievement_desc_six_months =>
      '6 ay! Artık sigara içmek senin için çok uzak bir anı.';

  @override
  String get achievement_title_nine_months => 'Yenilenme';

  @override
  String get achievement_desc_nine_months =>
      '9 ay! Vücudun kendini neredeyse tamamen yeniledi.';

  @override
  String get achievement_title_one_year => 'Altın Yıl';

  @override
  String get achievement_desc_one_year =>
      'Tam 1 yıl! Hayatında yepyeni bir sayfa açtın.';

  @override
  String get achievement_title_two_years => 'İrade Ustası';

  @override
  String get achievement_desc_two_years =>
      '2 yıl! Sarsılmaz bir karakter ve disiplin inşa ettiniz.';

  @override
  String get achievement_title_three_years => 'Potansiyelini Keşfet';

  @override
  String get achievement_desc_three_years =>
      '3 yıl! Sınırlarını aştın, artık bambaşka bir seviyedesin.';

  @override
  String get achievement_title_five_years => 'Ömürlük Özgürlük';

  @override
  String get achievement_desc_five_years =>
      '5 yıl! Artık risklerin sigara içmeyenlerle neredeyse aynı.';

  @override
  String get achievement_title_ten_years => 'Efsane';

  @override
  String get achievement_desc_ten_years =>
      '10 yıl! Sen artık bu mücadelenin efsanesisin.';

  @override
  String get achievement_title_fifteen_years => 'Sarsılmaz Miras';

  @override
  String get achievement_desc_fifteen_years =>
      '15 yıl! Başarın gelecek nesiller için sönmeyecek bir ışık ve ilham kaynağı.';

  @override
  String get login => 'Giriş Yap';

  @override
  String get signUp => 'Kayıt Ol';

  @override
  String get welcomeBackSubtitle =>
      'Dumanı dağıtmak ve yaşamın renklerini yeniden keşfetmek için hesabına giriş yap';

  @override
  String get signUpSubtitle =>
      'Dumanı dağıtmak ve yaşamın renklerini yeniden keşfetmek için hesabını oluştur';

  @override
  String get emailHint => 'Kullanıcı Adı / E-posta';

  @override
  String get passwordHint => 'Şifre';

  @override
  String get rememberMe => 'Beni hatırla';

  @override
  String get orContinueWith => 'veya şunla devam et';

  @override
  String get signInWithGoogle => 'Google ile giriş yap';

  @override
  String get dontHaveAccount => 'Hesabın yok mu? ';

  @override
  String get alreadyHaveAccount => 'Zaten bir hesabın var mı? ';

  @override
  String get signupText => 'Kayıt Ol';

  @override
  String get createdBy => 'Nefes+ tarafından oluşturuldu';

  @override
  String get motivationOptionHealth => 'Sağlık';

  @override
  String get motivationOptionSavings => 'Tasarruf';

  @override
  String get motivationOptionFamily => 'Aile & Sevdiklerim';

  @override
  String get motivationOptionPerformance => 'Spor / Performans';

  @override
  String get crisisOptionMorningCoffee => 'Sabah Kahvesi';

  @override
  String get crisisOptionAfterMeal => 'Yemek Sonrası';

  @override
  String get crisisOptionWorkStress => 'İş Stresi';

  @override
  String get crisisOptionNight => 'Gece Yalnızlığı';

  @override
  String get onboardingStep1Title => 'Dumanı Dağıt, Yaşamı Keşfet';

  @override
  String get onboardingStep1Desc =>
      'Daha güçlü bir sen için ilk adımı at. Özgürlüğe giden bu yolda potansiyelini ortaya çıkar.';

  @override
  String get onboardingStep2Title => 'Kişisel Bilgiler & Bırakma Tarihi';

  @override
  String get onboardingStep3Title => 'Günlük Tüketim Detayları';

  @override
  String get onboardingStep4Title => 'Ekonomik Değerler & Geçmiş';

  @override
  String get onboardingStep5Title => 'Ana Bırakma Motivasyonunuz';

  @override
  String get onboardingStep5Desc =>
      'Sizi bu kararı almaya en çok teşvik eden nedeni seçin:';

  @override
  String get onboardingStep6Title => 'En Kritik Kriz Saatiniz';

  @override
  String get onboardingStep6Desc =>
      'Sigara isteğinizin en yoğun olduğu anı seçin:';

  @override
  String get nameHint => 'Örn. Kadir Can';

  @override
  String get nameLabel => 'Adınız ve Soyadınız';

  @override
  String get cigarettesPerDayHint => '20';

  @override
  String get cigarettesPerDayLabel => 'Günde kaç adet sigara içiyordunuz?';

  @override
  String get packPriceLabel2 => 'Güncel paket fiyatı (₺)';

  @override
  String get yearsSmokedLabel2 => 'Kaç yıldır sigara kullanıyorsunuz?';

  @override
  String get datePickerLabel => 'Bırakma Tarihi ve Saati';

  @override
  String get selectDate => 'Tarih Seçin';

  @override
  String get buttonContinue => 'İLERLE';

  @override
  String get buttonGetStarted => 'YOLCULUĞA BAŞLA';

  @override
  String get certificatesTitle => 'SERTİFİKALARIM';

  @override
  String get searchCertificateHint => 'Sertifika veya gün ara...';

  @override
  String get filterAll => 'Tümü';

  @override
  String get filterEarned => 'Kazanılanlar';

  @override
  String get filterLocked => 'Kilitliler';

  @override
  String get certificateNotFound => 'Sertifika Bulunamadı';

  @override
  String certificateNotFoundQuery(String query) {
    return '\'$query\' aramasına uygun sertifika bulunamadı.';
  }

  @override
  String get certificateNotFoundFilter =>
      'Seçili filtre kategorisinde gösterilecek sertifika yok.';

  @override
  String get clearFilters => 'Filtreleri Temizle';

  @override
  String targetTime(String target, int percent) {
    return 'Hedef: $target • %$percent Tamamlandı';
  }

  @override
  String earnedTime(String target) {
    return 'KAZANILDI • $target';
  }

  @override
  String get completed => 'TAMAMLANDI';

  @override
  String get locked => 'KİLİTLİ';

  @override
  String get inProgress => 'DEVAM EDİYOR';

  @override
  String get preview => 'Önizle';

  @override
  String get share => 'Paylaş';

  @override
  String get download => 'İndir';

  @override
  String get shareSuccess => 'Sertifika paylaşım için hazırlanıyor... 📄';

  @override
  String get downloadSuccess => 'Sertifika yüksek kalitede indiriliyor... 🖼️';

  @override
  String get biologicalTarget => 'YAKLAŞAN BİYOLOJİK HEDEF';

  @override
  String get suppressUrge => 'İSTEK BASTIRMA';

  @override
  String get totalSavingsEarned => 'KAZANILAN TASARRUF';

  @override
  String get totalNotSmoked => 'İÇİLMEYEN SİGARA';

  @override
  String get totalNotSmokedSub => 'İçilmeyen';

  @override
  String get savingsEarned => 'Kazanılan Tasarruf';

  @override
  String get shareAchievement => 'BAŞARIYI PAYLAŞ';

  @override
  String achievementShared(String title) {
    return '$title başarısı paylaşıldı';
  }

  @override
  String get target => 'Hedef';

  @override
  String get cancel => 'İptal';

  @override
  String get update => 'Güncelle';

  @override
  String get save => 'Kaydet';

  @override
  String get financialSavingsCardTitle => 'KAZANILAN TASARRUF';

  @override
  String get cigarettesNotSmokedCardTitle => 'İÇİLMEYEN SİGARA';

  @override
  String get pieces => 'Adet';

  @override
  String get upcomingBiologicalTarget => 'YAKLAŞAN BİYOLOJİK HEDEF';

  @override
  String get dreamChest => 'HAYAL SANDIĞI';

  @override
  String get cravingsSuppression => 'İSTEK BASTIRMA';

  @override
  String get oneMinuteDeepBreathing => '1 Dakikalık Derin Nefes';

  @override
  String get start => 'Başlat';

  @override
  String get days => 'Gün';

  @override
  String get weeks => 'Hafta';

  @override
  String get months => 'Ay';

  @override
  String get years => 'Yıl';

  @override
  String greetingMorning1(String userName) {
    return 'Günaydın $userName! Bugün dumansız harika bir gün olsun.';
  }

  @override
  String greetingMorning2(String userName) {
    return 'Günaydın $userName! Güne taptaze ve sağlıklı başla.';
  }

  @override
  String greetingMorning3(String userName) {
    return 'Yeni bir gün, yeni bir zafer! Aynen böyle devam et $userName.';
  }

  @override
  String greetingMorning4(String userName) {
    return 'Günaydın $userName; ciğerlerin bugün temiz hava için sana teşekkür ediyor.';
  }

  @override
  String greetingNoon1(String userName) {
    return 'İyi öğleden sonraları $userName! Harika iş çıkarıyorsun.';
  }

  @override
  String greetingNoon2(String userName) {
    return 'Günün yarısı bitti! Güçlü kal $userName.';
  }

  @override
  String greetingNoon3(String userName) {
    return 'İyi günler $userName; özgürlüğe giden yolda her saat çok değerli.';
  }

  @override
  String greetingNoon4(String userName) {
    return 'Bugün harika gidiyorsun $userName!';
  }

  @override
  String greetingEvening1(String userName) {
    return 'İyi akşamlar $userName! Başarılı bir günü daha geride bıraktın.';
  }

  @override
  String greetingEvening2(String userName) {
    return 'Gün batıyor. Temiz kalmaya devam ettiğin için tebrikler $userName.';
  }

  @override
  String greetingEvening3(String userName) {
    return 'İyi akşamlar $userName; iyi dinlen ve ilerlemeni kutla.';
  }

  @override
  String greetingEvening4(String userName) {
    return 'Bugünü de fethettin $userName. Huzurlu bir akşam dileriz.';
  }

  @override
  String greetingNight1(String userName) {
    return 'İyi geceler $userName! İyi uyu ve yarın daha güçlü uyan.';
  }

  @override
  String greetingNight2(String userName) {
    return 'Dumansız bir gün daha bitti. İyi geceler $userName.';
  }

  @override
  String greetingNight3(String userName) {
    return 'Rahat uyu $userName. Sen uyurken bedenin iyileşiyor.';
  }

  @override
  String greetingNight4(String userName) {
    return 'Tatlı rüyalar $userName. Yarın ileriye doğru yeni bir adım.';
  }

  @override
  String greetingCrisisApproaching(String userName) {
    return 'Kritik saat yaklaşıyor $userName; bir bardak su al ve iradene odaklan! 🛡️';
  }

  @override
  String greetingWaterReminder(String userName) {
    return 'İyi günler $userName; ciğerlerini ve bedenini tazelemek için bir bardak su içtin mi? 💧';
  }

  @override
  String greetingMorning(String userName) {
    return 'Günaydın, $userName';
  }

  @override
  String greetingAfternoon(String userName) {
    return 'Tünaydın, $userName';
  }

  @override
  String greetingEvening(String userName) {
    return 'İyi akşamlar, $userName';
  }

  @override
  String greetingNight(String userName) {
    return 'Huzurlu geceler, $userName';
  }

  @override
  String get greetingWelcome => 'Hoş Geldiniz';

  @override
  String get setRewardTitle => 'Birikimlerinle Kendine Bir Ödül Koy';

  @override
  String get setRewardDesc => 'Biriken paranla hedefini seçmek için dokun.';

  @override
  String goalRemainingInfo(String amount, int percent) {
    return 'Kalan: $amount (%$percent tamamlandı)';
  }

  @override
  String goalReachedInfo(int percent) {
    return 'Hedefe Ulaşıldı! 🎉 (%$percent tamamlandı)';
  }

  @override
  String get aboutAppTitle => 'Uygulama Hakkında';

  @override
  String get aboutTitle => 'Nefes+ Hakkında';

  @override
  String get aboutDescription =>
      'Nefes+, iradenizi çelikleştirmek, sağlığınızı ve bütçenizi korumak için tasarlanmış yenilikçi bir dijital disiplin ve performans asistanıdır.';

  @override
  String get developerLabel => 'Geliştirici: Kadir Cansaray';

  @override
  String get developerEmailCopied => 'Geliştirici e-postası kopyalandı 📧';

  @override
  String get allRightsReserved => '© 2026 Nefes+. Tüm hakları saklıdır.';

  @override
  String get profileTitle => 'PROFİL';

  @override
  String get profilePhotoUpdated => 'Profil fotoğrafınız güncellendi! 🎉';

  @override
  String get selectProfilePhoto => 'Profil Fotoğrafı Seç';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galeri';

  @override
  String get premiumMember => 'PREMIUM ÜYE';

  @override
  String get changePassword => 'Şifre Değiştir';

  @override
  String get secureSignOut => 'Güvenli Çıkış';

  @override
  String get criticalOperations => 'KRİTİK İŞLEMLER';

  @override
  String get deleteAccount => 'Hesabımı Sil';

  @override
  String get changePasswordTitle => 'Şifre Değiştir';

  @override
  String get newPasswordHint => 'Yeni Şifre (En az 6 karakter)';

  @override
  String get authReasonChangePassword =>
      'Şifrenizi değiştirmek için lütfen kimliğinizi doğrulayın';

  @override
  String get authReasonDeleteAccount =>
      'Hesabınızı silmek için lütfen kimliğinizi doğrulayın';

  @override
  String get deleteAccountTitle => 'Hesabı Sil';

  @override
  String get deleteAccountConfirmation =>
      'Hesabınızı ve tüm verilerinizi silmek istediğinize emin misiniz? Bu işlem geri alınamaz.';

  @override
  String get deleteAccountConfirmButton => 'HESABI SİL';

  @override
  String get passwordUpdateSuccess => 'Şifreniz başarıyla güncellendi';

  @override
  String get quitInfoTitle => 'Bırakma Bilgilerim';

  @override
  String get habitAndHistory => 'Alışkanlık & Geçmiş';

  @override
  String get quitTimeLabel => 'Sigara Bırakma Zamanı';

  @override
  String get dailySmokedLabel => 'Günde İçilen';

  @override
  String get packSizeInPackLabel => 'Paketteki Adet';

  @override
  String get yearsSmokedLabelFull => 'Sigara Kullanım Süresi (Yıl)';

  @override
  String get financialSettings => 'Finansal Ayarlar';

  @override
  String get currencyLabel => 'Para Birimi';

  @override
  String get currentPackPriceLabel => 'Güncel Paket Fiyatı';

  @override
  String get financialNote =>
      '💡 Güncellenen paket fiyatı bugünden itibaren tasarruf hesaplamalarına yansıtılacaktır.';

  @override
  String get timePerCigaretteLabel => 'Bir Sigara İçme Süresi (Dk)';

  @override
  String get psychologyAndStrategy => 'Psikoloji & Bildirim Stratejisi';

  @override
  String get criticalCrisisHoursLabel => 'En Kritik Kriz Saatleriniz';

  @override
  String get primaryMotivationsLabel => 'Ana Bırakma Motivasyonlarınız';

  @override
  String get personalVictoryNoteLabel => 'Kişisel Zafer Notunuz';

  @override
  String get personalVictoryNoteHint =>
      'Kendinize verdiğiniz sözü buraya yazın...';

  @override
  String get saveChanges => 'Değişiklikleri Kaydet';

  @override
  String get savedSuccess => 'Kaydedildi!';

  @override
  String get infoUpdatedSuccess => 'Bilgileriniz başarıyla güncellendi! 🎉';

  @override
  String get invalidDateTitle => 'Geçersiz Bırakma Tarihi';

  @override
  String get invalidDateBody =>
      'Sigara bırakma tarihi ve saati gelecek bir zaman olamaz. Lütfen bugünü veya geçmiş bir tarihi seçiniz.';

  @override
  String get invalidInputsTitle => 'Hatalı Bilgi Girişi';

  @override
  String get invalidInputsBody =>
      'Günde içilen sigara, paket adedi ve paket fiyatı eksi veya 0 değerinde olamaz. Lütfen geçerli pozitif sayılar giriniz.';

  @override
  String get ok => 'TAMAM';

  @override
  String get languageAndRegionSelection => 'DİL VE BÖLGE SEÇİMİ';

  @override
  String get typographyFontTitle => 'YAZI TİPİ SEÇİMİ';

  @override
  String get typographyFontLabel => 'Yazı Tipi';

  @override
  String get notificationsAndAlerts => 'Bildirimler ve Uyarılar';

  @override
  String get notificationsAndAlertsSub =>
      'Hatırlatıcılar ve motivasyon mesajları';

  @override
  String get pushNotifications => 'Anlık Bildirimler';

  @override
  String get pushNotificationsSub => 'Önemli kilometre taşlarında bildirim al';

  @override
  String get customScheduleTitle => 'Özel Bildirim Takvimi';

  @override
  String get customScheduleSub => 'Günün özel saatlerinde destek mesajı al';

  @override
  String get languageAndRegion => 'Dil ve Bölge';

  @override
  String get preparingCertificateShare =>
      'Sertifika görseli paylaşım için hazırlanıyor... 🖼️';

  @override
  String get downloadingCertificate => 'Sertifika cihazınıza indiriliyor... 💾';

  @override
  String certificateSaved(String path) {
    return 'Sertifika kaydedildi: $path 🖼️';
  }

  @override
  String get shareAction => 'PAYLAŞ';

  @override
  String get oneHour => '1 SAAT';

  @override
  String daysCompleted(String days) {
    return '$days GÜN Tamamlandı';
  }

  @override
  String targetDays(String days) {
    return 'Hedef: $days GÜN';
  }

  @override
  String get rankPureBreath => 'SAF NEFES';

  @override
  String get rankSteelWill => 'ÇELİK İRADE';

  @override
  String get goBack => 'Geri Dön';

  @override
  String get dashboardSmokeFreeTime => 'DUMANSIZ ZAMAN';

  @override
  String get dashboardLifeGained => 'KAZANILAN ÖMÜR';

  @override
  String get dashboardNotSmoked => 'İÇİLMEYEN SİGARA';

  @override
  String get dashboardTotalSavings => 'TOPLAM TASARRUF';

  @override
  String get dashboardCleanBreath => 'TEMİZ NEFES';

  @override
  String get dashboardCurrentRank => 'GÜNCEL UNVAN';

  @override
  String get dashboardWillpowerStreak => 'İRADE STREAK';

  @override
  String get dashboardHealthPurification => 'SAĞLIK ARINMASI';

  @override
  String get dashboardEarningPower => 'KAZANÇ GÜCÜ';

  @override
  String get dashboardSelectMood => 'RUH HALİNİ SEÇ';

  @override
  String get waterAdd => 'SU EKLE';

  @override
  String get waterSubtract => 'SU AZALT';

  @override
  String get waterSettings => 'SU AYARLARI';

  @override
  String get waterDailyTarget => 'Günlük Su Hedefi';

  @override
  String get waterPeriodicReminder => 'Periyodik Su Hatırlatıcı';

  @override
  String get waterGoalCheckReminder => 'Günün Sonunda Hedef Kontrolü';

  @override
  String waterAddedMessage(int amount) {
    return '💧 $amount ml su eklendi';
  }

  @override
  String waterSubtractedMessage(int amount) {
    return '💧 $amount ml su azaltıldı';
  }
}
