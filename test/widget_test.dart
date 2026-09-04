import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:zero_smoke/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/dashboard_provider.dart';

// Side-effect'leri (Firebase, DB vb.) önlemek için Mock Notifier
class MockDashboardNotifier extends DashboardNotifier {
  @override
  DashboardState build() {
    return DashboardState(
      quitDate: DateTime.now(),
    );
  }
  
  @override
  void updateState(DashboardState newState) {
    state = newState;
  }
}

void main() {
  group('SplashScreen Dynamic Slogan Tests', () {
    test('Unified motto string test', () {
      final now = DateTime.now();
      expect(
        SplashScreen.getDynamicSlogan(now),
        "Dumanı geride bırak, kendi rengini bul !!!",
      );
    });
  });

  testWidgets('Onboarding screen shows correct title', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          // Notifier'ı override ederek test ortamında güvenli çalışmasını sağlıyoruz
          dashboardNotifierProvider.overrideWith(() => MockDashboardNotifier()),
          currentUserProvider.overrideWithValue(null),
        ],
        child: const MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('tr'),
          home: OnboardingScreen(),
        ),
      ),
    );

    // Localization yüklenmesi için bekle
    await tester.pump(const Duration(seconds: 1));

    // Onboarding header'da "yeni bir başlangıç" metninin varlığını kontrol et
    expect(find.textContaining('yeni bir başlangıç', findRichText: true), findsOneWidget);
  });
}
