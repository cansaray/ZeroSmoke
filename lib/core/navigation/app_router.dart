import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../features/achievements/presentation/screens/certificate_viewer_screen.dart';
import '../../features/achievements/presentation/screens/certificates_screen.dart';
import '../../features/auth/presentation/screens/auth_wrapper.dart';
import '../../features/dashboard/presentation/screens/analytics_dashboard.dart';
import '../../features/dashboard/presentation/screens/avoided_detail_screen.dart';
import '../../features/dashboard/presentation/screens/main_navigation_screen.dart';
import '../../features/dashboard/presentation/screens/savings_detail_screen.dart';
import '../services/certificate_service.dart';
import '../../features/onboarding/presentation/screens/language_selection_screen.dart';

/// Global RouteObserver for RouteAware lifecycle callbacks
final RouteObserver<PageRoute<dynamic>> routeObserver = RouteObserver<PageRoute<dynamic>>();

Widget metricFlightShuttleBuilder(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final Hero toHero = toHeroContext.widget as Hero;
  return DefaultTextStyle(
    style: DefaultTextStyle.of(toHeroContext).style,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: toHero.child,
    ),
  );
}

/// Centralized Route Factory managing named routes with Cupertino motion ergonomics
abstract class AppRouter {
  static const String initialRoute = '/';
  static const String mainNavigation = '/main';
  static const String savingsDetail = '/savings_detail';
  static const String avoidedDetail = '/avoided_detail';
  static const String certificates = '/certificates';
  static const String certificateViewer = '/certificate_viewer';
  static const String dayCycleDemo = '/day_cycle_demo';
  static const String analyticsDashboard = '/analytics_dashboard';
  static const String languageSelection = '/language_selection';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case initialRoute:
        return CupertinoPageRoute<dynamic>(
          builder: (_) => const AuthWrapper(),
          settings: settings,
        );
      case mainNavigation:
        return CupertinoPageRoute<dynamic>(
          builder: (_) => const MainNavigationScreen(),
          settings: settings,
        );
      case savingsDetail:
        return PageRouteBuilder<dynamic>(
          settings: settings,
          pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
              const SavingsDetailScreen(),
          transitionsBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
            final CurvedAnimation curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: child,
            );
          },
        );
      case avoidedDetail:
        return PageRouteBuilder<dynamic>(
          settings: settings,
          pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
              const AvoidedDetailScreen(),
          transitionsBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
            final CurvedAnimation curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: child,
            );
          },
        );
      case certificates:
        return CupertinoPageRoute<dynamic>(
          builder: (_) => const CertificatesScreen(),
          settings: settings,
        );
      case certificateViewer:
        final params = settings.arguments as CertificateParams?;
        if (params == null) {
          return _errorRoute(settings);
        }
        return CupertinoPageRoute<dynamic>(
          builder: (_) => CertificateViewerScreen(params: params),
          settings: settings,
        );
      case dayCycleDemo:
        return CupertinoPageRoute<dynamic>(
          builder: (_) => const Scaffold(
            backgroundColor: Color(0xFF0F1115),
            body: Center(
              child: Text(
                "Premium Dark Theme Aktif",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          settings: settings,
        );
      case analyticsDashboard:
        return CupertinoPageRoute<dynamic>(
          builder: (_) => const AnalyticsDashboard(),
          settings: settings,
        );
      case languageSelection:
        final bool isFromSettings = (settings.arguments as bool?) ?? false;
        return CupertinoPageRoute<dynamic>(
          builder: (_) => LanguageSelectionScreen(isFromSettings: isFromSettings),
          settings: settings,
        );
      default:
        return _errorRoute(settings);
    }
  }

  static Route<dynamic> _errorRoute(RouteSettings settings) {
    return CupertinoPageRoute<dynamic>(
      builder: (_) => Scaffold(
        backgroundColor: const Color(0xFF0D0F12),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text("Sayfa Bulunamadı"),
        ),
        body: const Center(
          child: Text(
            "İstenen sayfa bulunamadı.",
            style: TextStyle(color: Colors.white70),
          ),
        ),
      ),
      settings: settings,
    );
  }
}
