import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';
import 'onboarding_screen.dart';

class LanguageSelectionScreen extends ConsumerStatefulWidget {
  final bool isFromSettings;

  const LanguageSelectionScreen({
    super.key,
    this.isFromSettings = false,
  });

  @override
  ConsumerState<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends ConsumerState<LanguageSelectionScreen> {
  late String _selectedLanguageCode;

  @override
  void initState() {
    super.initState();
    _selectedLanguageCode = _determineInitialLanguage();
  }

  /// Determines initial pre-selected language code:
  /// Current app locale or system locale if supported, fallback to 'en'.
  String _determineInitialLanguage() {
    final Locale currentLocale = ref.read(localeProvider);
    final String currentCode = currentLocale.languageCode;

    final bool isCurrentSupported = supportedAppLanguages.any((AppLanguage l) => l.code == currentCode);
    if (isCurrentSupported) {
      return currentCode;
    }

    final Locale systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final String systemCode = systemLocale.languageCode;
    final bool isSystemSupported = supportedAppLanguages.any((AppLanguage l) => l.code == systemCode);

    if (isSystemSupported) {
      return systemCode;
    }

    return 'en';
  }

  Future<void> _saveAndProceed() async {
    HapticFeedback.mediumImpact();

    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setLanguageSelected();

    final Locale newLocale = Locale(_selectedLanguageCode);
    await ref.read(localeProvider.notifier).setLocale(newLocale);

    if (!mounted) return;

    if (widget.isFromSettings) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return const OnboardingScreen();
          },
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.ofTime(dateTime: DateTime.now());
    final Color accentColor = SmokeFreeColorEngine.getColorFromQuitDate(
      ref.read(preferencesServiceProvider).savedQuitDate,
    );
    final Color onAccentColor = SmokeFreeColorEngine.contrastOn(accentColor);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              theme.topSkyColor,
              theme.horizonColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // Header Section
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (widget.isFromSettings) ...<Widget>[
                          IconButton(
                            icon: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: theme.textPrimary,
                              size: 20,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            DynamicTranslations.get(_selectedLanguageCode, 'select_language_title'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: theme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DynamicTranslations.get(_selectedLanguageCode, 'select_language_subtitle'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: theme.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // 9-Language Glassmorphism Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.0,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: supportedAppLanguages.length,
                    itemBuilder: (BuildContext context, int index) {
                      final AppLanguage lang = supportedAppLanguages[index];
                      final bool isSelected = lang.code == _selectedLanguageCode;

                      return _buildLanguageCard(lang, isSelected, theme, accentColor, onAccentColor);
                    },
                  ),
                ),
              ),

              // Bottom Continue Action Button
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _saveAndProceed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: onAccentColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      widget.isFromSettings
                          ? DynamicTranslations.get(_selectedLanguageCode, 'save')
                          : DynamicTranslations.get(_selectedLanguageCode, 'btn_continue'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageCard(
    AppLanguage lang,
    bool isSelected,
    DayCycleTheme theme,
    Color accentColor,
    Color onAccentColor,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected
                ? accentColor.withValues(alpha: theme.isLightPhase ? 0.22 : 0.24)
                : theme.glassCardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? accentColor : theme.glassBorderColor,
              width: isSelected ? 2.5 : 1.0,
            ),
            boxShadow: isSelected
                ? <BoxShadow>[
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.32),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ]
                : <BoxShadow>[],
          ),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _selectedLanguageCode = lang.code;
              });
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Top Row: Flag and Check indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        lang.flag,
                        style: const TextStyle(fontSize: 26),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? accentColor : Colors.transparent,
                          border: Border.all(
                            color: isSelected ? accentColor : theme.textSecondary.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: onAccentColor,
                              )
                            : null,
                      ),
                    ],
                  ),

                  // Bottom Column: Native Name & English Name
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        lang.nativeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected ? theme.textPrimary : theme.textPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lang.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
