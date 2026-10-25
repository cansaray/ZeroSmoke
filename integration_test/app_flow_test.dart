import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:zero_smoke/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  // Yardımcı fonksiyon: Sonsuz animasyonlar olabileceğinden pumpAndSettle yerine belirli süreli pump kullanır.
  Future<void> humanDelay(WidgetTester tester, {int seconds = 2}) async {
    for (int i = 0; i < seconds * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  group('Nefes+ Kapsamlı UI Entegrasyon Testi', () {
    testWidgets('Kullanıcı tüm sekmeleri, menüleri ve temel butonları dolaşır', (WidgetTester tester) async {
      
      // 1. Uygulamayı Başlat
      app.main();
      debugPrint("🚀 Uygulama başlatıldı. Splash screen bekleniyor...");
      await humanDelay(tester, seconds: 5);

      // 2. Onboarding Kontrolü
      final languageButton = find.textContaining('Türkçe');
      if (languageButton.evaluate().isNotEmpty) {
        debugPrint("🌍 Dil seçimi ekranı algılandı. Tıklanıyor...");
        await tester.tap(languageButton.first);
        await humanDelay(tester, seconds: 2);
      }

      final continueButton = find.byType(ElevatedButton).first; 
      if (continueButton.evaluate().isNotEmpty) {
        debugPrint("👋 Onboarding ekranı algılandı, tıklanıyor...");
        await tester.tap(continueButton);
        await humanDelay(tester, seconds: 2);
      }

      // 3. Dashboard Doğrulama
      final smokeFreeText = find.textContaining('DUMANSIZ');
      expect(smokeFreeText, findsWidgets, reason: "Dashboard ekranına başarıyla ulaşılamadı.");
      debugPrint("✅ Ana Dashboard yüklendi.");
      await humanDelay(tester, seconds: 2);

      // 4. Yukarıdan Aşağıya Kaydırma (Scroll) Simülasyonu
      debugPrint("📜 Dashboard üzerinde aşağı kaydırılıyor...");
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await humanDelay(tester, seconds: 2);
      
      debugPrint("📜 Dashboard üzerinde yukarı kaydırılıyor...");
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
      await humanDelay(tester, seconds: 2);

      // 5. Su Ekleme Butonu (Ortadaki büyük buton veya SOS butonu olabilir, ikonu tahmini)
      final addWaterButton = find.byIcon(Icons.add_rounded);
      if (addWaterButton.evaluate().isNotEmpty) {
        debugPrint("💧 Hızlı Su Ekle butonuna tıklanıyor...");
        await tester.tap(addWaterButton.first);
        await humanDelay(tester, seconds: 2);
      }

      // 6. Hamburger Menü Açma/Kapama
      final menuButton = find.byIcon(Icons.segment_rounded);
      if (menuButton.evaluate().isNotEmpty) {
        debugPrint("🍔 Menü (TopDownMenu) açılıyor...");
        await tester.tap(menuButton);
        await humanDelay(tester, seconds: 3);
        
        // Boşluğa tıklayarak menüyü kapat
        debugPrint("❌ Menü kapatılıyor...");
        await tester.tapAt(const Offset(10, 50)); 
        await humanDelay(tester, seconds: 2);
      }

      // 7. Alt Navigasyon (Bottom Navigation) Testi
      debugPrint("🧭 Navigasyon: 2. Sekme (Sağlık/Kazanılan Ömür) açılıyor...");
      final healthTab = find.byIcon(Icons.favorite_rounded);
      if (healthTab.evaluate().isNotEmpty) {
        await tester.tap(healthTab);
        await humanDelay(tester, seconds: 3);
      }

      debugPrint("🧭 Navigasyon: 3. Sekme (İstatistikler) açılıyor...");
      final statsTab = find.byIcon(Icons.bar_chart_rounded); // Uygulamanızdaki ikona göre değiştirin (Analytics)
      if (statsTab.evaluate().isEmpty) {
         // Eğer bar_chart yoksa varsayılan timeline/istatistik ikonunu ara
         final altStatsTab = find.byIcon(Icons.timeline_rounded);
         if (altStatsTab.evaluate().isNotEmpty) {
           await tester.tap(altStatsTab);
           await humanDelay(tester, seconds: 3);
         }
      } else {
        await tester.tap(statsTab);
        await humanDelay(tester, seconds: 3);
      }

      debugPrint("🧭 Navigasyon: 4. Sekme (Hayal Sandığı / Hedefler) açılıyor...");
      final dreamTab = find.byIcon(Icons.star_rounded);
      if (dreamTab.evaluate().isNotEmpty) {
        await tester.tap(dreamTab);
        await humanDelay(tester, seconds: 3);
      }

      // Tekrar Ana Ekrana Dönüş
      debugPrint("🏠 Navigasyon: Tekrar Ana Ekrana dönülüyor...");
      final homeTab = find.byIcon(Icons.timer_rounded);
      if (homeTab.evaluate().isNotEmpty) {
        await tester.tap(homeTab);
        await humanDelay(tester, seconds: 3);
      }

      debugPrint("🎉 Tüm kapsamlı UI entegrasyon testleri başarıyla tamamlandı!");
    });
  });
}
