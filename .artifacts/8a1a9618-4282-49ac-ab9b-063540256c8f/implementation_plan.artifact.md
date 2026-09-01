# Tema ve Hava Durumu Özelliklerinin Kaldırılması Planı

Bu plan, uygulamadaki dinamik tema (gün doğumu/batımı) ve hava durumu fonksiyonlarını tamamen kaldırarak, uygulamanın yalnızca kullanıcının seçtiği sabit temayı kullanmasını sağlamayı amaçlar.

## Kullanıcı İncelemesi Gerekenler
- Dinamik tema seçeneği ayarlardan kaldırılacaktır.
- Hava durumu test menüsü ayarlardan kaldırılacaktır.
- Uygulama artık sistemin açık/koyu tema ayarına göre otomatik değişmeyecek, sadece seçilen renk temasını kullanacaktır.

## Önerilen Değişiklikler

### Core - Tema ve Ayarlar
---
#### [MODIFY] [theme_provider.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/theme/theme_provider.dart)
- `_applyDynamicTheme` ve `toggleDynamicTheme` fonksiyonları kaldırılacak.
- `ThemeNotifier` başlatılırken sadece kayıtlı temayı yükleyecek.
- `Geolocator` ve `sunrise_sunset_calc` bağımlılıkları temizlenecek.

#### [MODIFY] [settings_model.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/settings/domain/models/settings_model.dart)
- `isDynamicTheme` alanı varsayılan olarak `false` yapılacak (geriye dönük uyumluluk için alan şimdilik tutulabilir ama kullanılmayacak).

### UI - Ayarlar Ekranı
---
#### [MODIFY] [settings_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/settings/presentation/screens/settings_screen.dart)
- Dinamik tema anahtarı (SwitchListTile) kaldırılacak.
- Hava durumu test menüsü (`_buildWeatherTester`) kaldırılacak.
- Tema seçici her zaman görünür olacak.

## Doğrulama Planı

### Manuel Doğrulama
- Ayarlar menüsünden farklı temalar seçilerek uygulamanın renklerinin değiştiği doğrulanacak.
- Uygulama kapatılıp açıldığında seçilen temanın korunduğu doğrulanacak.
- Ayarlar menüsünde "Dinamik Tema" ve "Hava Durumu" bölümlerinin artık olmadığı kontrol edilecek.
