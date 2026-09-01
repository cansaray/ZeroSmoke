# Premium Holographic UI & Sayı Formatlama Planı

Bu plan, uygulamanın görsel kimliğini "Senior Designer" bakış açısıyla daha premium ve modern bir seviyeye taşımayı ve sayıların okunabilirliğini artırmayı amaçlamaktadır.

## Kullanıcı İncelemesi Gerekenler

- **Renk Değişimi**: Mevcut düz yeşil zemin yerine, holografik kartların daha iyi görünmesi için derin koyu bir zemin (Dark Premium) kullanılacaktır. Yeşil renk, marka kimliğini korumak adına vurgu rengi (accent color) olarak kalacaktır.
- **Holografik Kartlar**: Kartlar yarı saydam (glassmorphism), ince beyaz kenarlıklı ve ışık yansımalı (iridescent) bir görünüme sahip olacaktır.

## Önerilen Değişiklikler

### [Core] [NumberUtils](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/core/utils/NumberUtils.kt) [NEW]

Sayıları binerli olarak nokta ile ayıran merkezi bir yardımcı sınıf eklenecek.
- `formatMoney(Double)`: 1.234,56 ₺ formatında.
- `formatNumber(Int)`: 1.234 formatında.

### [UI] [Color.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/ui/theme/Color.kt) [MODIFY]

Holografik tasarım için yeni renkler ve gradyanlar tanımlanacak.
- `HoloGradient`: Gümüş, eflatun ve camgöbeği karışımı.
- `DeepDark`: Arka plan için kullanılacak derin lacivert/siyah tonu.

### [UI] [DashboardScreen.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/features/dashboard/DashboardScreen.kt) [MODIFY]

- **Zemin**: Mevcut `FreshMint` yerine `DeepDark` gradyanına geçilecek.
- **Kartlar**: `MetricCard` ve `MotivationCard` bileşenleri holografik efektle (ışık süzmesi animasyonu dahil) güncellenecek.
- **Sayılar**: `NumberUtils` kullanılarak formatlanacak.

### [UI] [Theme.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/ui/theme/Theme.kt) [MODIFY]

Status bar ve navigasyon çubuğu renkleri yeni karanlık temaya uyum sağlayacak şekilde güncellenecek.

---

## Doğrulama Planı

### Otomatik Testler
- `NumberUtilsTest` oluşturularak farklı sayı gruplarının (10, 1000, 1000000) doğru formatlandığı kontrol edilecek.

### Manuel Doğrulama
- Dashboard ekranında sayıların nokta ile ayrıldığı görülecek.
- Kartların holografik/cam (glass) efekti ve zemin uyumu kontrol edilecek.
- Farklı ekran boyutlarında kart diziliminin bozulmadığı test edilecek.
