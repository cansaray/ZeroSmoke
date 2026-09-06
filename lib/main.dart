import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:workmanager/workmanager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/theme/theme_provider.dart';
import 'package:zero_smoke/features/auth/presentation/screens/auth_wrapper.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/services/remote_config_service.dart';
import 'package:zero_smoke/core/services/memory_cleanup_guard.dart';
import 'package:zero_smoke/core/services/currency_rate_service.dart';

import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/features/dashboard/domain/motivation_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    try {
      // Background isolate initialization
      await Firebase.initializeApp();
      final ProviderContainer container = ProviderContainer();
      await container.read(remoteConfigServiceProvider).initialize();
      return Future.value(true);
    } catch (e) {
      debugPrint("Background task error: $e");
      return Future.value(false);
    }
  });
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (kDebugMode) {
    // debugPrint("Handling a background message: ${message.messageId}");
  }
}

class AppObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (kDebugMode) {
      /*
      print('''
{
  "provider": "${provider.name ?? provider.runtimeType}",
  "newValue": "$newValue"
}''');
      */
    }
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    // debugPrint('PROVIDER ERROR: ${provider.name ?? provider.runtimeType} - $error');
  }
}

/// Non-blocking font pre-caching to eliminate FOUT (Flash of Unstyled Text)
Future<void> _precacheFonts() async {
  try {
    await Future.wait(<Future<dynamic>>[
      GoogleFonts.pendingFonts(<TextStyle>[
        GoogleFonts.plusJakartaSans(),
        GoogleFonts.jetBrainsMono(),
        GoogleFonts.cinzel(),
        GoogleFonts.playfairDisplay(),
        GoogleFonts.outfit(),
        GoogleFonts.syne(),
      ]),
    ]).timeout(const Duration(seconds: 2));
  } catch (e) {
    debugPrint('Font precaching completed with non-blocking status: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Automated Memory Cleanup Guard & Image Cache Boundaries (50 MB Max)
  MemoryCleanupGuard.instance.initialize();

  // Font & Currency Rate Pre-caching (Non-blocking)
  unawaited(_precacheFonts());
  unawaited(CurrencyRateService.precacheOnAppLaunch());

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Notifications
  await NotificationService.initialize();

  // Initialize Motivation Service
  await MotivationService.initialize();

  // Initialize SharedPreferences
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  const FlutterSecureStorage secureStorage = FlutterSecureStorage();

  // Initialize Remote Config
  final ProviderContainer container = ProviderContainer(
    observers: <ProviderObserver>[AppObserver()],
    overrides: <Override>[
      preferencesServiceProvider.overrideWithValue(PreferencesService(prefs, secureStorage)),
    ],
  );
  await container.read(remoteConfigServiceProvider).initialize();

  // Session Persistence Check
  final PreferencesService prefService = container.read(preferencesServiceProvider);
  final User? currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser != null) {
    // Google ile giriş yapanlar kalsın
    final bool isGoogleUser = currentUser.providerData.any((UserInfo p) => p.providerId == 'google.com');
    
    if (!isGoogleUser) {
      // E-posta kullanıcısı ise: Her iki bilgi de hatırlanmıyorsa oturumu kapat
      final bool rememberBoth = prefService.rememberEmail && prefService.rememberPassword;
      if (!rememberBoth) {
        await FirebaseAuth.instance.signOut();
      }
    }
  }

  // Workmanager
  await Workmanager().initialize(callbackDispatcher);

  // Crashlytics
  FlutterError.onError = (FlutterErrorDetails errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Messaging
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // Ads
  await MobileAds.instance.initialize();
  
  // Date formatting initialization for all supported locales
  for (final Locale locale in AppLocalizations.supportedLocales) {
    await initializeDateFormatting(locale.toString());
  }
  
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ZeroSmokeApp(),
    ),
  );
}

class ZeroSmokeApp extends ConsumerWidget {
  const ZeroSmokeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale locale = ref.watch(localeProvider);
    final ThemeData themeData = ref.watch(themeDataProvider);
    
    // Initialize global observers
    ref.watch(milestoneObserverProvider);

    return MaterialApp(
      title: 'ZeroSmoke',
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: themeData,
      home: const AuthWrapper(),
    );
  }
}
