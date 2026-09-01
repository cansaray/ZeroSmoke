# Modernizasyon ve Onboarding İyileştirmeleri Planı

Bu plan, kullanıcının talepleri doğrultusunda onboarding sürecini iyileştirmeyi, varsayılan sigara fiyatını güncellemeyi ve dashboard üzerindeki kredi butonlarını daha modern bir hale getirmeyi hedefler.

## Kullanıcı İncelemesi Gerekli

> [!IMPORTANT]
> Varsayılan sigara paketi fiyatı 130 TL olarak güncellenecektir. Bu değer, yeni kullanıcılar ve onboarding sürecindeki varsayılan değerleri etkileyecektir.

## Önerilen Değişiklikler

### Domain ve State Katmanı

#### [MODIFY] [tree_model.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/domain/models/tree_model.dart)
- Varsayılan `packPrice` değerini `70.0`'dan `130.0`'a yükseltilecek.

#### [MODIFY] [dashboard_provider.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/providers/dashboard_provider.dart)
- `DashboardNotifier` build metodundaki varsayılan `packPrice` `130.0` olarak güncellenecek.

---

### Onboarding ve Ayarlar

#### [MODIFY] [onboarding_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/onboarding/presentation/screens/onboarding_screen.dart)
- `_priceController` varsayılan değeri "130" yapılacak.
- `_pickDate` metodu `_pickDateTime` olarak güncellenerek tarih ve saat seçimi sağlanacak.
- Arayüzde seçilen tarih ve saat (HH:mm formatında) gösterilecek.

#### [MODIFY] [edit_settings_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/settings/presentation/screens/edit_settings_screen.dart)
- `_saveSettings` içindeki fallback `packPrice` değeri `130.0` olarak güncellenecek.

---

### UI ve Görsellik

#### [MODIFY] [dashboard_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/screens/dashboard_screen.dart)
- `_creditButton` tasarımı modernize edilecek:
    - Kredi sayısı göstergesi (badge) daha şık ve okunaklı hale getirilecek.
    - Glassmorphism etkisi artırılarak butonun derinliği iyileştirilecek.
    - Kredi sayısı büyüdükçe (örn. 100+) taşmaları önleyecek esnek bir yapı kurulacak.

## Doğrulama Planı

### Otomatik Testler
- Onboarding sürecinin tamamlanabildiği ve verilerin doğru kaydedildiği manuel olarak doğrulanacak.

### Manuel Doğrulama
- Onboarding ekranında tarih ve saat seçimi yapılabildiği kontrol edilecek.
- Dashboard'da kredi butonlarının yeni tasarımı görsel olarak incelenecek.
- Sigara paketi fiyatının varsayılan olarak 130 TL geldiği teyit edilecek.
