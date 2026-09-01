import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:workmanager/workmanager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zero_smoke/core/models/quote.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import 'package:zero_smoke/features/wallpaper/services/wallpaper_generator_service.dart';


import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/theme/theme_provider.dart';
import 'package:zero_smoke/core/theme/app_theme.dart';
import 'package:zero_smoke/core/database/isar_service.dart';
import 'package:zero_smoke/features/auth/presentation/screens/auth_wrapper.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/services/remote_config_service.dart';

import 'package:zero_smoke/features/wallpaper/providers/wallpaper_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/core/services/quote_service.dart';
import 'package:zero_smoke/core/services/wallpaper_service.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:zero_smoke/core/services/notification_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    try {
      // Background isolate initialization
      await Firebase.initializeApp();
      final ProviderContainer container = ProviderContainer();
      await container.read(remoteConfigServiceProvider).initialize();
      
      if (task == "wallpaper_update") {
        final IsarService isar = container.read(isarServiceProvider);
        final UserStats? stats = await isar.getUserStats();
        final bool isCrisis = stats != null && <int>[3, 7, 21].contains(DateTime.now().difference(stats.quitDate).inDays);

        final QuoteService quoteService = container.read(quoteServiceProvider);
        final AppThemeModel theme = isCrisis ? AppTheme.themes['crisis']! : container.read(themeProvider).currentTheme;
        final WallpaperGeneratorService generator = container.read(wallpaperGeneratorServiceProvider);
        
        // Load settings for background task
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final bool applyToLock = prefs.getBool('wallpaper_apply_lock') ?? true;
        final bool applyToHome = prefs.getBool('wallpaper_apply_home') ?? false;
        final int templateIndex = prefs.getInt('wallpaper_template_index') ?? 2;

        final Quote? quote = await quoteService.getRandomQuote(isCrisis: isCrisis);
        if (quote != null) {
          final Uint8List bytes = await generator.generateWallpaperBytes(
            quote: quote.text,
            theme: theme,
            templateIndex: templateIndex,
          );
          
          await WallpaperService.setWallpaper(
            bytes,
            applyToLockScreen: applyToLock,
            applyToHomeScreen: applyToHome,
          );
        }
      }
      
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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Notifications
  await NotificationService.initialize();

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
