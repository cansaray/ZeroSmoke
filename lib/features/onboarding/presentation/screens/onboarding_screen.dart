import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

import '../../../../core/services/new_year_2027_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../dashboard/domain/models/user_stats.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../../dashboard/presentation/screens/main_navigation_screen.dart';
import 'onboarding_translations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> with TickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  DateTime? _selectedDate;

  late final AnimationController _appearanceController;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _countController = TextEditingController(text: '20');
  final TextEditingController _packSizeController = TextEditingController(text: '20');
  final TextEditingController _priceController = TextEditingController(text: '130');
  final TextEditingController _yearsController = TextEditingController(text: '5');
  final TextEditingController _ageController = TextEditingController(text: '25');

  final String _selectedUserPath = 'active_fighter';
  final Set<String> _selectedMotivations = <String>{'Sağlık'};
  final Set<String> _selectedCrisisHours = <String>{'Sabah Kahvesi'};

  int _currentStep = 0;
  final int _totalSteps = 6;
  bool _isLoading = false;
  String _selectedCurrency = '₺';

  final List<String> _motivationOptions = <String>[
    'Sağlık',
    'Tasarruf',
    'Aile & Sevdiklerim',
    'Spor / Performans',
    'Bağımlılıktan Özgürlük',
    'Cilt & Genç Görünüm',
    'Temiz Nefes & Koku',
    'Özgüven & İrade',
  ];

  final List<String> _crisisHourOptions = <String>[
    'Sabah Kahvesi',
    'Yemek Sonrası',
    'İş Stresi',
    'Gece Yalnızlığı',
    'Sosyal Ortam',
    'Trafik & Sürüş',
    'Can Sıkıntısı',
    'Çay & Mola Anları',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedCurrency = CurrencyFormatter.activeSymbol;

    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    unawaited(_loadPreferredDailyCigs());
  }

  Future<void> _loadPreferredDailyCigs() async {
    final int? preferredCigs = await NewYear2027Service.getPreferredDailyCigs();
    if (preferredCigs != null && preferredCigs > 0 && mounted) {
      setState(() {
        _countController.text = preferredCigs.toString();
      });
    }
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    _nameController.dispose();
    _countController.dispose();
    _packSizeController.dispose();
    _priceController.dispose();
    _yearsController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    final String langCode = ref.read(localeProvider).languageCode;
    if (_currentStep == 1) {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(DynamicTranslations.get(langCode, 'onboarding_error_name')),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    } else if (_currentStep == 2) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(DynamicTranslations.get(langCode, 'onboarding_error_date')),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      if (_countController.text.trim().isEmpty || _packSizeController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(DynamicTranslations.get(langCode, 'onboarding_error_consumption')),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    } else if (_currentStep == 3) {
      if (_priceController.text.trim().isEmpty || _yearsController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(DynamicTranslations.get(langCode, 'onboarding_error_cost')),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      HapticFeedback.lightImpact();
    } else {
      unawaited(_startJourney());
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _startJourney() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    HapticFeedback.heavyImpact();

    try {
      final String fullName = _nameController.text.trim();
      final DateTime quitDate = _selectedDate ?? DateTime.now();

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (fullName.isNotEmpty) {
        await prefs.setString('user_full_name', fullName);
        await ref.read(userDisplayNameProvider.notifier).setDisplayName(fullName);
      }
      final String motivationStr = _selectedMotivations.join(', ');
      final String crisisStr = _selectedCrisisHours.join(', ');

      await prefs.setString('user_main_motivation', motivationStr);
      await prefs.setString('user_critical_crisis_hour', crisisStr);
      await prefs.setString('user_quit_date', quitDate.toIso8601String());

      final bool isTr = ref.read(localeProvider).languageCode == 'tr';
      unawaited(
        NotificationService.scheduleCrisisHourNotifications(
          _selectedCrisisHours.toList(),
          isTurkish: isTr,
        ),
      );

      await CurrencyFormatter.updateSymbol(_selectedCurrency);

      final UserStats stats = UserStats()
        ..userPath = _selectedUserPath
        ..userAge = int.tryParse(_ageController.text.trim()) ?? 25
        ..quitDate = quitDate
        ..dailyConsumption = int.tryParse(_countController.text.trim()) ?? 20
        ..cigarettesInPacket = int.tryParse(_packSizeController.text.trim()) ?? 20
        ..packetCost = double.tryParse(_priceController.text.trim().replaceAll(',', '.')) ?? 130.0
        ..yearsSmoked = int.tryParse(_yearsController.text.trim()) ?? 5
        ..mainMotivation = motivationStr
        ..criticalCrisisHour = crisisStr
        ..dreamChestName = ''
        ..dreamChestCost = 0.0;

      await ref.read(userStatsNotifierProvider.notifier).updateStats(stats);
      ref.invalidate(userStatsNotifierProvider);
      ref.invalidate(quitStatsProvider);

      if (mounted) {
        unawaited(
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const MainNavigationScreen()),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)?.errorSavingData(e.toString()) ?? 'Veri kaydetme hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Computes estimated annual savings from current form inputs for live motivation preview.
  double get _estimatedAnnualSavings {
    final int daily = int.tryParse(_countController.text.trim()) ?? 20;
    final int packSize = (int.tryParse(_packSizeController.text.trim()) ?? 20).clamp(1, 100);
    final double price = double.tryParse(_priceController.text.trim().replaceAll(',', '.')) ?? 0.0;
    if (daily <= 0 || price <= 0) return 0.0;
    return (daily / packSize) * price * 365.0;
  }

  @override
  Widget build(BuildContext context) {
    final DayCycleTheme dayCycleTheme = ref.watch(dayCycleThemeProvider);
    final Color targetAccent = SmokeFreeColorEngine.getColorFromQuitDate(_selectedDate);

    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: targetAccent),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, Color? animatedColor, Widget? child) {
        final Color accent = animatedColor ?? targetAccent;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color.lerp(dayCycleTheme.topSkyColor, accent, 0.10) ?? dayCycleTheme.topSkyColor,
                  dayCycleTheme.horizonColor,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: <Widget>[
                  _buildStepper(dayCycleTheme, accent),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _buildQuotePanel(dayCycleTheme, accent),
                            const SizedBox(height: 24),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              transitionBuilder: (Widget switcherChild, Animation<double> animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0.06, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: switcherChild,
                                  ),
                                );
                              },
                              child: KeyedSubtree(
                                key: ValueKey<int>(_currentStep),
                                child: _buildStepContent(dayCycleTheme, accent),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildBottomNavigation(dayCycleTheme, accent),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStepper(DayCycleTheme theme, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List<Widget>.generate(_totalSteps, (int index) {
          final bool isActive = index <= _currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              margin: EdgeInsets.only(right: index == _totalSteps - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: isActive ? accent : Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
                boxShadow: isActive
                    ? <BoxShadow>[
                        BoxShadow(
                          color: accent.withValues(alpha: 0.45),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
            ),
          );
        }),
      ),
    );
  }

  IconData _getStepQuoteIcon(int step) {
    switch (step) {
      case 0:
        return Icons.rocket_launch_rounded;
      case 1:
        return Icons.auto_awesome_rounded;
      case 2:
        return Icons.favorite_rounded;
      case 3:
        return Icons.savings_rounded;
      case 4:
        return Icons.local_fire_department_rounded;
      case 5:
        return Icons.bolt_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  Widget _buildQuotePanel(DayCycleTheme theme, Color accent) {
    final String langCode = ref.watch(localeProvider).languageCode;
    final int stepNumber = _currentStep + 1;

    final String badge = OnboardingTranslations.get(langCode, 'q${stepNumber}_badge');
    final String normal1 = OnboardingTranslations.get(langCode, 'q${stepNumber}_n1');
    final String highlight = OnboardingTranslations.get(langCode, 'q${stepNumber}_h');
    final String normal2 = OnboardingTranslations.get(langCode, 'q${stepNumber}_n2');
    final Color brightAccent = Color.lerp(accent, Colors.white, 0.25) ?? accent;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey<int>(_currentStep),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accent.withValues(alpha: 0.24),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    accent.withValues(alpha: 0.26),
                    accent.withValues(alpha: 0.11),
                    Colors.black.withValues(alpha: 0.22),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: accent.withValues(alpha: 0.58),
                  width: 1.4,
                ),
              ),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    right: -6,
                    top: -12,
                    child: Icon(
                      Icons.format_quote_rounded,
                      size: 82,
                      color: accent.withValues(alpha: 0.12),
                    ),
                  ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Container(
                          width: 4.5,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                brightAccent,
                                accent,
                                accent.withValues(alpha: 0.4),
                              ],
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: accent.withValues(alpha: 0.7),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 15, 18, 17),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (badge.isNotEmpty) ...<Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.55),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Icon(
                                          _getStepQuoteIcon(_currentStep),
                                          size: 13.5,
                                          color: brightAccent,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            badge,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w900,
                                              color: brightAccent,
                                              letterSpacing: 1.1,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 11),
                                ],
                                RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      color: theme.textPrimary,
                                      height: 1.42,
                                    ),
                                    children: <InlineSpan>[
                                      TextSpan(text: normal1),
                                      TextSpan(
                                        text: highlight,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w900,
                                          color: brightAccent,
                                          letterSpacing: 0.45,
                                          shadows: <Shadow>[
                                            Shadow(
                                              color: accent.withValues(alpha: 0.55),
                                              blurRadius: 12,
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextSpan(text: normal2),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(DayCycleTheme theme, Color accent) {
    switch (_currentStep) {
      case 0:
        return _buildStep1Welcome(theme, accent);
      case 1:
        return _buildStep2NameAndPath(theme, accent);
      case 2:
        return _buildStep3PathInputs(theme, accent);
      case 3:
        return _buildStep4Financial(theme, accent);
      case 4:
        return _buildStep5Motivation(theme, accent);
      case 5:
        return _buildStep6CrisisHour(theme, accent);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1Welcome(DayCycleTheme theme, Color accent) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        const SizedBox(height: 16),
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.14),
              border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 32,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.air_rounded, size: 72, color: accent),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          l10n.onboardingStep1Title,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.onboardingStep1Desc,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            color: theme.textSecondary,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildStep2NameAndPath(DayCycleTheme theme, Color accent) {
    final String langCode = ref.read(localeProvider).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 8),
        _buildSectionTitle(OnboardingTranslations.get(langCode, 'profile_title'), theme),
        const SizedBox(height: 8),
        Text(
          OnboardingTranslations.get(langCode, 'profile_desc'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        _buildGlassTextField(
          controller: _nameController,
          label: OnboardingTranslations.get(langCode, 'profile_hint'),
          hint: OnboardingTranslations.get(langCode, 'profile_eg'),
          icon: Icons.person_outline_rounded,
          theme: theme,
          accent: accent,
        ),
      ],
    );
  }

  Widget _buildStep3PathInputs(DayCycleTheme theme, Color accent) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isTr = ref.watch(localeProvider).languageCode == 'tr';
    final Duration elapsed = _selectedDate != null
        ? DateTime.now().difference(_selectedDate!).isNegative
            ? Duration.zero
            : DateTime.now().difference(_selectedDate!)
        : Duration.zero;
    final String stageName = SmokeFreeColorEngine.getStageLabel(elapsed, isTurkish: isTr);

    final List<({String label, DateTime date})> datePresets = <({String label, DateTime date})>[
      if (NewYear2027Service.isNewYearWindow())
        (label: '✨ 2027 (1 Ocak)', date: DateTime(2027, 1, 1)),
      (label: isTr ? 'Şu an' : 'Now', date: DateTime.now()),
      (label: isTr ? 'Dün' : 'Yesterday', date: DateTime.now().subtract(const Duration(days: 1))),
      (label: isTr ? '1 Hafta' : '1 Week', date: DateTime.now().subtract(const Duration(days: 7))),
      (label: isTr ? '1 Ay' : '1 Month', date: DateTime.now().subtract(const Duration(days: 30))),
    ];

    final List<int> quickCounts = <int>[5, 10, 15, 20, 30];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(child: _buildSectionTitle(l10n.onboardingStep3Title, theme)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent.withValues(alpha: 0.45)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    stageName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildDatePickerField(theme, accent),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: datePresets.map((({String label, DateTime date}) preset) {
            return ActionChip(
              label: Text(preset.label),
              onPressed: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedDate = preset.date);
              },
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              labelStyle: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: accent.withValues(alpha: 0.3)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _buildGlassTextField(
          controller: _countController,
          label: l10n.cigarettesPerDayLabel,
          hint: '20',
          icon: Icons.smoking_rooms_rounded,
          keyboardType: TextInputType.number,
          theme: theme,
          accent: accent,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        Row(
          children: quickCounts.map((int count) {
            final bool isSelected = _countController.text.trim() == count.toString();
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _countController.text = count.toString());
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: count == quickCounts.last ? 0 : 6),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? accent.withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? accent : theme.glassBorderColor,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? accent : theme.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _buildGlassTextField(
          controller: _packSizeController,
          label: l10n.onboardingPackSizeHint,
          hint: '20',
          icon: Icons.inventory_2_rounded,
          keyboardType: TextInputType.number,
          theme: theme,
          accent: accent,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildStep4Financial(DayCycleTheme theme, Color accent) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isTr = ref.watch(localeProvider).languageCode == 'tr';
    final List<String> currencies = <String>['₺', '\$', '€', '£'];
    final Color onAccent = SmokeFreeColorEngine.contrastOn(accent);

    // Prevent duplicate currency symbol when ARB label already includes "(₺)"
    final String cleanPriceBase = l10n.packPriceLabel2.replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '');
    final double annualSavings = _estimatedAnnualSavings;
    final String formattedAnnual = NumberFormat('#,##0', isTr ? 'tr_TR' : 'en_US').format(annualSavings.round());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle(l10n.onboardingStep4Title, theme),
        const SizedBox(height: 16),
        Text(
          l10n.currencyLabel,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.glassBorderColor),
          ),
          child: Row(
            children: currencies.map((String symbol) {
              final bool isSelected = _selectedCurrency == symbol;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _selectedCurrency = symbol);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isSelected ? accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      symbol,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? onAccent : theme.textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildGlassTextField(
          controller: _priceController,
          label: '$cleanPriceBase ($_selectedCurrency)',
          hint: '130',
          icon: Icons.payments_rounded,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          theme: theme,
          accent: accent,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        _buildGlassTextField(
          controller: _yearsController,
          label: l10n.yearsSmokedLabel2,
          hint: '5',
          icon: Icons.history_rounded,
          keyboardType: TextInputType.number,
          theme: theme,
          accent: accent,
        ),
        if (annualSavings > 0) ...<Widget>[
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.savings_rounded, color: accent, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        isTr ? 'Tahmini Yıllık Tasarrufun' : 'Estimated Yearly Savings',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: theme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '~$formattedAnnual $_selectedCurrency',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _getMotivationLabel(BuildContext context, String item) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String langCode = ref.read(localeProvider).languageCode;
    switch (item) {
      case 'Sağlık':
        return l10n.motivationOptionHealth;
      case 'Tasarruf':
        return l10n.motivationOptionSavings;
      case 'Aile & Sevdiklerim':
        return l10n.motivationOptionFamily;
      case 'Spor / Performans':
        return l10n.motivationOptionPerformance;
      case 'Bağımlılıktan Özgürlük':
        return OnboardingTranslations.get(langCode, 'mot_freedom');
      case 'Cilt & Genç Görünüm':
        return OnboardingTranslations.get(langCode, 'mot_skin');
      case 'Temiz Nefes & Koku':
        return OnboardingTranslations.get(langCode, 'mot_fresh');
      case 'Özgüven & İrade':
        return OnboardingTranslations.get(langCode, 'mot_confidence');
      default:
        return item;
    }
  }

  IconData _getMotivationIcon(String item) {
    switch (item) {
      case 'Sağlık':
        return Icons.favorite_rounded;
      case 'Tasarruf':
        return Icons.savings_rounded;
      case 'Aile & Sevdiklerim':
        return Icons.family_restroom_rounded;
      case 'Spor / Performans':
        return Icons.fitness_center_rounded;
      case 'Bağımlılıktan Özgürlük':
        return Icons.lock_open_rounded;
      case 'Cilt & Genç Görünüm':
        return Icons.face_retouching_natural_rounded;
      case 'Temiz Nefes & Koku':
        return Icons.spa_rounded;
      case 'Özgüven & İrade':
        return Icons.psychology_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  Widget _buildMultiSelectHeader({
    required String title,
    required String description,
    required int selectedCount,
    required DayCycleTheme theme,
    required Color accent,
  }) {
    final String langCode = ref.watch(localeProvider).languageCode;
    final String multiHint = OnboardingTranslations.get(langCode, 'multi_select_hint');
    final String selectedSuffix = OnboardingTranslations.get(langCode, 'selected_suffix');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle(title, theme),
        const SizedBox(height: 6),
        Text(
          description,
          style: GoogleFonts.plusJakartaSans(fontSize: 13.5, color: theme.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.checklist_rounded, size: 14, color: accent),
                  const SizedBox(width: 5),
                  Text(
                    '$multiHint • $selectedCount $selectedSuffix',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResponsiveOptionGrid({
    required List<String> options,
    required Set<String> selectedSet,
    required String Function(String) labelBuilder,
    required IconData Function(String) iconBuilder,
    required DayCycleTheme theme,
    required Color accent,
    required ValueChanged<String> onToggle,
  }) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < options.length; i += 2) {
      final String first = options[i];
      final String? second = i + 1 < options.length ? options[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _buildSelectableCard(
                  title: labelBuilder(first),
                  icon: iconBuilder(first),
                  isSelected: selectedSet.contains(first),
                  theme: theme,
                  accent: accent,
                  onTap: () => onToggle(first),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: second != null
                    ? _buildSelectableCard(
                        title: labelBuilder(second),
                        icon: iconBuilder(second),
                        isSelected: selectedSet.contains(second),
                        theme: theme,
                        accent: accent,
                        onTap: () => onToggle(second),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < options.length) {
        rows.add(const SizedBox(height: 8));
      }
    }
    return Column(children: rows);
  }

  Widget _buildStep5Motivation(DayCycleTheme theme, Color accent) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildMultiSelectHeader(
          title: l10n.onboardingStep5Title,
          description: l10n.onboardingStep5Desc,
          selectedCount: _selectedMotivations.length,
          theme: theme,
          accent: accent,
        ),
        const SizedBox(height: 16),
        _buildResponsiveOptionGrid(
          options: _motivationOptions,
          selectedSet: _selectedMotivations,
          labelBuilder: (String item) => _getMotivationLabel(context, item),
          iconBuilder: _getMotivationIcon,
          theme: theme,
          accent: accent,
          onToggle: (String item) {
            HapticFeedback.selectionClick();
            setState(() {
              if (_selectedMotivations.contains(item)) {
                if (_selectedMotivations.length > 1) {
                  _selectedMotivations.remove(item);
                }
              } else {
                _selectedMotivations.add(item);
              }
            });
          },
        ),
      ],
    );
  }

  String _getCrisisHourLabel(BuildContext context, String item) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String langCode = ref.read(localeProvider).languageCode;
    switch (item) {
      case 'Sabah Kahvesi':
        return l10n.crisisOptionMorningCoffee;
      case 'Yemek Sonrası':
        return l10n.crisisOptionAfterMeal;
      case 'İş Stresi':
        return l10n.crisisOptionWorkStress;
      case 'Gece Yalnızlığı':
        return l10n.crisisOptionNight;
      case 'Sosyal Ortam':
        return OnboardingTranslations.get(langCode, 'crisis_social');
      case 'Trafik & Sürüş':
        return OnboardingTranslations.get(langCode, 'crisis_driving');
      case 'Can Sıkıntısı':
        return OnboardingTranslations.get(langCode, 'crisis_boredom');
      case 'Çay & Mola Anları':
        return OnboardingTranslations.get(langCode, 'crisis_tea_break');
      default:
        return item;
    }
  }

  IconData _getCrisisHourIcon(String item) {
    switch (item) {
      case 'Sabah Kahvesi':
        return Icons.coffee_rounded;
      case 'Yemek Sonrası':
        return Icons.restaurant_rounded;
      case 'İş Stresi':
        return Icons.work_outline_rounded;
      case 'Gece Yalnızlığı':
        return Icons.nights_stay_rounded;
      case 'Sosyal Ortam':
        return Icons.groups_rounded;
      case 'Trafik & Sürüş':
        return Icons.directions_car_rounded;
      case 'Can Sıkıntısı':
        return Icons.hourglass_empty_rounded;
      case 'Çay & Mola Anları':
        return Icons.local_cafe_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  Widget _buildStep6CrisisHour(DayCycleTheme theme, Color accent) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildMultiSelectHeader(
          title: l10n.onboardingStep6Title,
          description: l10n.onboardingStep6Desc,
          selectedCount: _selectedCrisisHours.length,
          theme: theme,
          accent: accent,
        ),
        const SizedBox(height: 16),
        _buildResponsiveOptionGrid(
          options: _crisisHourOptions,
          selectedSet: _selectedCrisisHours,
          labelBuilder: (String item) => _getCrisisHourLabel(context, item),
          iconBuilder: _getCrisisHourIcon,
          theme: theme,
          accent: accent,
          onToggle: (String item) {
            HapticFeedback.selectionClick();
            setState(() {
              if (_selectedCrisisHours.contains(item)) {
                if (_selectedCrisisHours.length > 1) {
                  _selectedCrisisHours.remove(item);
                }
              } else {
                _selectedCrisisHours.add(item);
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildSelectableCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required DayCycleTheme theme,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final Color onAccent = SmokeFreeColorEngine.contrastOn(accent);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? accent.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accent : theme.glassBorderColor,
            width: isSelected ? 1.6 : 0.8,
          ),
          boxShadow: isSelected
              ? <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: 0.20),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(6.5),
              decoration: BoxDecoration(
                color: isSelected ? accent.withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: isSelected ? accent : theme.textSecondary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? theme.textPrimary : theme.textPrimary.withValues(alpha: 0.88),
                ),
              ),
            ),
            const SizedBox(width: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: isSelected ? accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? accent : theme.textSecondary.withValues(alpha: 0.35),
                  width: 1.4,
                ),
              ),
              child: isSelected ? Icon(Icons.check_rounded, size: 12.5, color: onAccent) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, DayCycleTheme theme) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: theme.textPrimary,
      ),
    );
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required DayCycleTheme theme,
    required Color accent,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.glassBorderColor, width: 0.8),
              ),
              child: TextFormField(
                controller: controller,
                keyboardType: keyboardType,
                onChanged: onChanged,
                style: GoogleFonts.plusJakartaSans(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(icon, color: accent),
                  hintText: hint,
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: theme.textSecondary.withValues(alpha: 0.45),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: accent, width: 1.5),
                  ),
                  enabledBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerField(DayCycleTheme theme, Color accent) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.datePickerLabel,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final DateTime? date = await showDatePicker(
              context: context,
              initialDate: _selectedDate ?? DateTime.now(),
              firstDate: DateTime(1950),
              lastDate: DateTime.now(),
            );
            if (date != null && mounted) {
              final TimeOfDay? time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_selectedDate ?? DateTime.now()),
              );
              if (time != null) {
                setState(() {
                  _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                });
              }
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.0),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.calendar_month_rounded, color: accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedDate == null
                            ? l10n.selectDate
                            : DateFormat('dd MMMM yyyy, HH:mm').format(_selectedDate!),
                        style: GoogleFonts.plusJakartaSans(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                        ),
                      ),
                    ),
                    Icon(Icons.edit_calendar_rounded, size: 18, color: theme.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation(DayCycleTheme theme, Color accent) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isLastStep = _currentStep == _totalSteps - 1;
    final Color onAccent = SmokeFreeColorEngine.contrastOn(accent);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: <Widget>[
            if (_currentStep > 0) ...<Widget>[
              IconButton(
                onPressed: _previousStep,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: theme.textPrimary,
                tooltip: 'Geri',
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      accent,
                      accent.withValues(alpha: 0.82),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: accent.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(onAccent),
                          ),
                        )
                      : Text(
                          isLastStep ? l10n.buttonGetStarted : l10n.buttonContinue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: onAccent,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
