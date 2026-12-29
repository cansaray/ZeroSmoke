import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:workmanager/workmanager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/navigation/app_router.dart';
import 'package:zero_smoke/core/theme/theme_provider.dart';

import 'package:zero_smoke/core/utils/app_logger.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/services/remote_config_service.dart';
import 'package:zero_smoke/core/services/memory_cleanup_guard.dart';
import 'package:zero_smoke/core/services/currency_rate_service.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';

import 'package:zero_smoke/core/database/isar_service.dart';
import 'package:zero_smoke/features/dashboard/data/repositories/isar_crisis_log_repository.dart';
import 'package:zero_smoke/features/dashboard/data/repositories/isar_dashboard_repository.dart';
import 'package:zero_smoke/features/dashboard/domain/repositories/crisis_log_repository.dart';
import 'package:zero_smoke/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/features/onboarding/presentation/screens/splash_screen.dart';

import 'package:zero_smoke/core/services/new_year_2027_service.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/core/services/home_widget_service.dart';
import 'package:zero_smoke/features/dashboard/domain/motivation_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    try {
      await Firebase.initializeApp();
      final ProviderContainer container = ProviderContainer();
      await container.read(remoteConfigServiceProvider).initialize();
      return true;
    } catch (e, stack) {
      AppLogger.error('Background task error', error: e, stackTrace: stack, tag: 'WorkManager');
      return false;
    }
  });
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class AppObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {}

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    AppLogger.error(
      'Provider ${provider.name ?? provider.runtimeType} failed',
      error: error,
      stackTrace: stackTrace,
      tag: 'Riverpod',
    );
  }
}

Future<void> _precacheFonts() async {
  try {
    await GoogleFonts.pendingFonts(<TextStyle>[
      GoogleFonts.plusJakartaSans(),
      GoogleFonts.rajdhani(),
      GoogleFonts.jetBrainsMono(),
    ]).timeout(const Duration(seconds: 2));
  } catch (e) {
    AppLogger.warning('Font precaching completed non-blocking: $e', tag: 'Startup');
  }
}

void main() {
  runZonedGuarded<void>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Lock app orientation strictly to Portrait mode on mobile devices
      if (!kIsWeb) {
        await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
      }

      // Automated Memory Cleanup Guard & Image Cache Boundaries (50 MB Max)
      MemoryCleanupGuard.instance.initialize();
      if (!kIsWeb) {
        HomeWidgetService.initialize();
      }

      // Parallel Execution of Core Critical Startup Services
      if (!kIsWeb) {
        try {
          await Firebase.initializeApp();
        } catch (e, stack) {
          AppLogger.error('Firebase init failed', error: e, stackTrace: stack, tag: 'Startup');
        }
      }
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await NewYear2027Service.initThemeMode();
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();

      final ProviderContainer container = ProviderContainer(
        observers: <ProviderObserver>[AppObserver()],
        overrides: <Override>[
          preferencesServiceProvider.overrideWithValue(PreferencesService(prefs, secureStorage)),
          dashboardRepositoryProvider.overrideWith(
            (Ref ref) => IsarDashboardRepository(ref.watch(isarServiceProvider)),
          ),
          crisisLogRepositoryProvider.overrideWith(
            (Ref ref) => IsarCrisisLogRepository(ref.watch(isarServiceProvider)),
          ),
        ],
      );

      // Crashlytics Global Handlers (native only)
      FlutterError.onError = (FlutterErrorDetails errorDetails) {
        if (kDebugMode) {
          FlutterError.presentError(errorDetails);
        }
        if (!kIsWeb) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
        }
      };
      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        if (!kIsWeb) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        }
        return true;
      };

      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      }

      // Lazy Date Formatting Initialization for Turkish & Current System Locale
      final String activeLocale = Intl.getCurrentLocale();
      unawaited(initializeDateFormatting('tr_TR'));
      unawaited(initializeDateFormatting(activeLocale));

      // Immediate Frame Render
      runApp(
        UncontrolledProviderScope(
          container: container,
          child: const ZeroSmokeApp(),
        ),
      );

      // Post-First-Frame Deferred Initialization of Non-Critical Background Services
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_initializeDeferredServices(container));
      });
    },
    (Object error, StackTrace stack) {
      AppLogger.error('Uncaught zoned error', error: error, stackTrace: stack, fatal: true, tag: 'Main');
    },
  );
}

Future<void> _initializeDeferredServices(ProviderContainer container) async {
  try {
    final List<Future<dynamic>> tasks = <Future<dynamic>>[
      MotivationService.initialize(),
      CurrencyRateService.precacheOnAppLaunch(),
      CurrencyFormatter.initSymbol(),
      _precacheFonts(),
    ];
    if (!kIsWeb) {
      tasks.addAll(<Future<dynamic>>[
        container.read(remoteConfigServiceProvider).initialize(),
        NotificationService.initialize().then((_) => NotificationService.scheduleNewYear2027CountdownNotification()),
        Workmanager().initialize(callbackDispatcher),
      ]);
    }
    await Future.wait<dynamic>(tasks);
  } catch (e, stack) {
    AppLogger.error('Deferred service initialization error', error: e, stackTrace: stack, tag: 'Startup');
  }
}

class ZeroSmokeApp extends ConsumerWidget {
  const ZeroSmokeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale locale = ref.watch(localeProvider);
    final ThemeData themeData = ref.watch(themeDataProvider);
    
    ref.watch(milestoneObserverProvider);

    return MaterialApp(
      title: 'Nefes+',
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: themeData,
      builder: (BuildContext context, Widget? child) {
        final DayCycleTheme dayCycleTheme = ref.watch(dayCycleThemeProvider);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                dayCycleTheme.topSkyColor,
                dayCycleTheme.horizonColor,
              ],
            ),
          ),
          child: RepaintBoundary(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      onGenerateRoute: AppRouter.onGenerateRoute,
      navigatorObservers: <NavigatorObserver>[routeObserver],
      home: const SplashScreen(),
    );
  }
}
