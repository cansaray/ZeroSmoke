import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/isar_service.dart';
import '../../../../core/database/firestore_service.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../dashboard/domain/models/user_stats.dart';
import '../../../dashboard/presentation/screens/main_navigation_screen.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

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
  final TextEditingController _countController = TextEditingController();
  final TextEditingController _packSizeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _ageController = TextEditingController(text: '25');

  // User Path Selection: 'active_fighter', 'veteran', 'pure_blood'
  String _selectedUserPath = 'active_fighter';

  // Selected Option Chips
  String _selectedMotivation = 'Sağlık';
  String _selectedCrisisHour = 'Sabah Kahvesi';

  int _currentStep = 0;
  final int _totalSteps = 6;
  bool _isLoading = false;

  final List<String> _motivationOptions = <String>[
    'Sağlık',
    'Tasarruf',
    'Aile & Sevdiklerim',
    'Spor / Performans',
  ];

  final List<String> _crisisHourOptions = <String>[
    'Sabah Kahvesi',
    'Yemek Sonrası',
    'İş Stresi',
    'Gece Yalnızlığı',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();

    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final User? user = ref.read(currentUserProvider);
        if (user?.displayName != null && user!.displayName!.isNotEmpty) {
          _nameController.text = user.displayName!;
        }
      } catch (_) {}
    });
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
    if (_currentStep == 1) {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lütfen adınızı girin"), backgroundColor: Colors.orange),
        );
        return;
      }
    } else if (_currentStep == 2) {
      if (_selectedUserPath == 'pure_blood') {
        if (_ageController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Lütfen mevcut yaşınızı girin"), backgroundColor: Colors.orange),
          );
          return;
        }
      } else {
        if (_selectedDate == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Lütfen bırakma tarihinizi seçin"), backgroundColor: Colors.orange),
          );
          return;
        }
        if (_countController.text.trim().isEmpty || _packSizeController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Lütfen tüketim bilgilerini eksiksiz doldurun"), backgroundColor: Colors.orange),
          );
          return;
        }
      }
    } else if (_currentStep == 3) {
      if (_selectedUserPath == 'pure_blood') {
        if (_priceController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Lütfen paket fiyatını girin"), backgroundColor: Colors.orange),
          );
          return;
        }
      } else {
        if (_priceController.text.trim().isEmpty || _yearsController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Lütfen maliyet ve kullanım süresini girin"), backgroundColor: Colors.orange),
          );
          return;
        }
      }
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      HapticFeedback.lightImpact();
    } else {
      _startJourney();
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
      final User? user = ref.read(currentUserProvider);
      final String fullName = _nameController.text.trim();

      if (fullName.isNotEmpty && user != null) {
        try {
          await user.updateDisplayName(fullName);
        } catch (e) {
          debugPrint("Failed to update display name: $e");
        }
      }
      
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_main_motivation', _selectedMotivation);
      await prefs.setString('user_critical_crisis_hour', _selectedCrisisHour);

      final bool isPure = _selectedUserPath == 'pure_blood';
      final int age = int.tryParse(_ageController.text.trim()) ?? 25;
      final int yearsProtected = math.max(0, age - 18);

      final UserStats stats = UserStats()
        ..uid = user?.uid
        ..userPath = _selectedUserPath
        ..userAge = age
        ..quitDate = isPure
            ? DateTime.now().subtract(Duration(days: yearsProtected * 365))
            : (_selectedDate ?? DateTime.now())
        ..dailyConsumption = isPure ? 20 : (int.tryParse(_countController.text) ?? 20)
        ..cigarettesInPacket = isPure ? 20 : (int.tryParse(_packSizeController.text) ?? 20)
        ..packetCost = double.tryParse(_priceController.text) ?? 60.0
        ..yearsSmoked = isPure ? yearsProtected : (int.tryParse(_yearsController.text) ?? 5)
        ..mainMotivation = _selectedMotivation
        ..criticalCrisisHour = _selectedCrisisHour
        ..dreamChestName = ""
        ..dreamChestCost = 0.0;

      await ref.read(isarServiceProvider).saveUserStats(stats);
      
      if (user != null) {
        try {
          await ref.read(firestoreServiceProvider)
              .saveUserStats(user.uid, stats)
              .timeout(const Duration(seconds: 10));
        } catch (e) {
          debugPrint("Cloud save failed or timed out: $e");
        }
      }
      
      if (mounted) {
        unawaited(Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)?.errorSavingData(e.toString()) ?? "Veri kaydetme hatası: $e"), 
            backgroundColor: Colors.red
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DayCycleTheme dayCycleTheme = ref.watch(dayCycleThemeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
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
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // 1. Dynamic Stepper (Progress Indicator)
              _buildStepper(dayCycleTheme),
              
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Modern Glass Quote Panel
                        _buildQuotePanel(dayCycleTheme),
                        const SizedBox(height: 28),

                        // Animated Step Contents
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (Widget child, Animation<double> animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.08, 0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: KeyedSubtree(
                            key: ValueKey<int>(_currentStep),
                            child: _buildStepContent(dayCycleTheme),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Navigation Bar & Action Button
              _buildBottomNavigation(dayCycleTheme),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. Dynamic Stepper Component
  Widget _buildStepper(DayCycleTheme theme) {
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
                color: isActive ? theme.accentColor : Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
                boxShadow: isActive
                    ? <BoxShadow>[
                        BoxShadow(
                          color: theme.accentColor.withValues(alpha: 0.4),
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

  /// 2. Glass Quote Panel Component
  Widget _buildQuotePanel(DayCycleTheme theme) {
    final List<Map<String, String>> stepQuotes = <Map<String, String>>[
      {
        'normal1': 'Hiç kimse geriye gidip yeni bir başlangıç yapamaz; ama bugün ',
        'highlight': 'YENİ BİR SON',
        'normal2': ' yapıp yeniden başlayabilirsin.',
      },
      {
        'normal1': 'Güçlü bir yolculuk, ',
        'highlight': 'KENDİNE VERDİĞİN İSİMLE',
        'normal2': ' ve doğru kimlikle başlar.',
      },
      {
        'normal1': 'Kendi potansiyelini keşfet, ',
        'highlight': 'BİYOLOJİK KORUMA',
        'normal2': ' seviyeni üst düzeye çıkar.',
      },
      {
        'normal1': 'Öne geçmenin sırrı ',
        'highlight': 'GELECEĞİNİ İNŞA ETMEKTİR.',
        'normal2': ' Bütçeni ve sağlığını yönet.',
      },
      {
        'normal1': 'Seni en çok ne güçlendirir? ',
        'highlight': 'MOTİVASYONUNU',
        'normal2': ' seç ve hedefine odaklan.',
      },
      {
        'normal1': 'Zor anlarını önceden bil, ',
        'highlight': 'İRADENİ ÇELİKLEŞTİR',
        'normal2': ' ve dumanı tamamen dağıt.',
      },
    ];

    final Map<String, String> currentQuote = stepQuotes[_currentStep];

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.ambientColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
                height: 1.45,
              ),
              children: <InlineSpan>[
                TextSpan(text: currentQuote['normal1']),
                TextSpan(
                  text: currentQuote['highlight'],
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w900,
                    color: theme.accentColor,
                    letterSpacing: 0.5,
                  ),
                ),
                TextSpan(text: currentQuote['normal2']),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 3. Step Content Router
  Widget _buildStepContent(DayCycleTheme theme) {
    switch (_currentStep) {
      case 0:
        return _buildStep1Welcome(theme);
      case 1:
        return _buildStep2NameAndPath(theme);
      case 2:
        return _buildStep3PathInputs(theme);
      case 3:
        return _buildStep4Financial(theme);
      case 4:
        return _buildStep5Motivation(theme);
      case 5:
        return _buildStep6CrisisHour(theme);
      default:
        return const SizedBox.shrink();
    }
  }

  // STEP 1: Welcome & Vision
  Widget _buildStep1Welcome(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        const SizedBox(height: 10),
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.accentColor.withValues(alpha: 0.15),
              border: Border.all(color: theme.accentColor.withValues(alpha: 0.3)),
            ),
            child: Icon(Icons.air_rounded, size: 72, color: theme.accentColor),
          ),
        ),
        const SizedBox(height: 24),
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
            fontSize: 14,
            color: theme.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // STEP 2: Name & Path Fork Selection Cards
  Widget _buildStep2NameAndPath(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle("Kullanıcı Profili & Kimlik", theme),
        const SizedBox(height: 16),
        _buildGlassTextField(
          controller: _nameController,
          label: l10n.nameLabel,
          hint: l10n.nameHint,
          icon: Icons.person_outline_rounded,
          theme: theme,
        ),
        const SizedBox(height: 20),
        _buildPathSelectionCards(theme),
      ],
    );
  }

  // Sleek Glassmorphism Segmented Control / Path Selection Cards
  Widget _buildPathSelectionCards(DayCycleTheme theme) {
    final List<Map<String, dynamic>> pathOptions = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'active_fighter',
        'title': 'Aktif Savaşçı',
        'subtitle': 'Sigarayı yeni bıraktım veya şu an bırakıyorum',
        'icon': Icons.local_fire_department_rounded,
        'color': const Color(0xFFFF007F), // Neon Pink
      },
      <String, dynamic>{
        'id': 'veteran',
        'title': 'Kıdemli',
        'subtitle': 'Sigarayı yıllar önce bıraktım',
        'icon': Icons.military_tech_rounded,
        'color': const Color(0xFFFFD700), // Gold
      },
      <String, dynamic>{
        'id': 'pure_blood',
        'title': 'Safkan',
        'subtitle': 'Hiç sigara içmedim (Taktik HUD Benchmarking)',
        'icon': Icons.shield_rounded,
        'color': const Color(0xFF00E676), // Neon Green
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          "Bırakma Yolculuğu Tipi",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        ...pathOptions.map((Map<String, dynamic> opt) {
          final bool isSelected = _selectedUserPath == opt['id'];
          final Color cardColor = opt['color'] as Color;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () {
                HapticFeedback.mediumImpact();
                setState(() {
                  _selectedUserPath = opt['id'] as String;
                });
              },
              borderRadius: BorderRadius.circular(18),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cardColor.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? cardColor : theme.glassBorderColor,
                        width: isSelected ? 1.8 : 0.8,
                      ),
                      boxShadow: isSelected
                          ? <BoxShadow>[
                              BoxShadow(
                                color: cardColor.withValues(alpha: 0.25),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ]
                          : <BoxShadow>[],
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? cardColor.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.06),
                          ),
                          child: Icon(opt['icon'] as IconData, color: isSelected ? cardColor : theme.textSecondary, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                opt['title'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : theme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                opt['subtitle'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: theme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded, color: cardColor, size: 22),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // STEP 3: Path Specific Inputs
  Widget _buildStep3PathInputs(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;

    if (_selectedUserPath == 'pure_blood') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle("Safkan Profil Detayları", theme),
          const SizedBox(height: 6),
          Text(
            "Hiç sigara içmediğiniz için kişisel finans ve korunan biyoloji simülasyonu yaşınız üzerinden hesaplanacaktır.",
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: theme.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 18),
          _buildGlassTextField(
            controller: _ageController,
            label: "Mevcut Yaşınız",
            hint: "25",
            icon: Icons.cake_rounded,
            keyboardType: TextInputType.number,
            theme: theme,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle(l10n.onboardingStep3Title, theme),
        const SizedBox(height: 16),
        _buildDatePickerField(theme),
        const SizedBox(height: 18),
        _buildGlassTextField(
          controller: _countController,
          label: l10n.cigarettesPerDayLabel,
          hint: l10n.cigarettesPerDayHint,
          icon: Icons.smoking_rooms_rounded,
          keyboardType: TextInputType.number,
          theme: theme,
        ),
        const SizedBox(height: 18),
        _buildGlassTextField(
          controller: _packSizeController,
          label: l10n.onboardingPackSizeHint,
          hint: l10n.cigarettesPerDayHint,
          icon: Icons.inventory_2_rounded,
          keyboardType: TextInputType.number,
          theme: theme,
        ),
      ],
    );
  }

  // STEP 4: Financial Balance Sheet / Pack Price
  Widget _buildStep4Financial(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;

    if (_selectedUserPath == 'pure_blood') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle("Finansal Karşılaştırma Fiyatı", theme),
          const SizedBox(height: 6),
          Text(
            "Ülkenizdeki veya bölgenizdeki güncel bir paket sigara fiyatını girin.",
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: theme.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 18),
          _buildGlassTextField(
            controller: _priceController,
            label: "Güncel Paket Fiyatı (₺)",
            hint: "60.0",
            icon: Icons.payments_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            theme: theme,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle(l10n.onboardingStep4Title, theme),
        const SizedBox(height: 16),
        _buildGlassTextField(
          controller: _priceController,
          label: l10n.packPriceLabel2,
          hint: "60.0",
          icon: Icons.payments_rounded,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          theme: theme,
        ),
        const SizedBox(height: 18),
        _buildGlassTextField(
          controller: _yearsController,
          label: l10n.yearsSmokedLabel2,
          hint: "5",
          icon: Icons.history_rounded,
          keyboardType: TextInputType.number,
          theme: theme,
        ),
      ],
    );
  }

  String _getMotivationLabel(BuildContext context, String item) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    switch (item) {
      case 'Sağlık': return l10n.motivationOptionHealth;
      case 'Tasarruf': return l10n.motivationOptionSavings;
      case 'Aile & Sevdiklerim': return l10n.motivationOptionFamily;
      case 'Spor / Performans': return l10n.motivationOptionPerformance;
      default: return item;
    }
  }

  // STEP 5: Main Motivation Chips
  Widget _buildStep5Motivation(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle(l10n.onboardingStep5Title, theme),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingStep5Desc,
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: theme.textSecondary),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _motivationOptions.map((String item) {
            final bool isSelected = _selectedMotivation == item;
            return ChoiceChip(
              label: Text(_getMotivationLabel(context, item)),
              selected: isSelected,
              onSelected: (bool selected) {
                if (selected) setState(() => _selectedMotivation = item);
              },
              selectedColor: theme.accentColor.withValues(alpha: 0.25),
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              labelStyle: GoogleFonts.plusJakartaSans(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? theme.accentColor : theme.textPrimary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? theme.accentColor : theme.glassBorderColor,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getCrisisHourLabel(BuildContext context, String item) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    switch (item) {
      case 'Sabah Kahvesi': return l10n.crisisOptionMorningCoffee;
      case 'Yemek Sonrası': return l10n.crisisOptionAfterMeal;
      case 'İş Stresi': return l10n.crisisOptionWorkStress;
      case 'Gece Yalnızlığı': return l10n.crisisOptionNight;
      default: return item;
    }
  }

  // STEP 6: Critical Crisis Hour Chips
  Widget _buildStep6CrisisHour(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle(l10n.onboardingStep6Title, theme),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingStep6Desc,
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: theme.textSecondary),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _crisisHourOptions.map((String item) {
            final bool isSelected = _selectedCrisisHour == item;
            return ChoiceChip(
              label: Text(_getCrisisHourLabel(context, item)),
              selected: isSelected,
              onSelected: (bool selected) {
                if (selected) setState(() => _selectedCrisisHour = item);
              },
              selectedColor: theme.accentColor.withValues(alpha: 0.25),
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              labelStyle: GoogleFonts.plusJakartaSans(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? theme.accentColor : theme.textPrimary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? theme.accentColor : theme.glassBorderColor,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // Shared Section Title
  Widget _buildSectionTitle(String title, DayCycleTheme theme) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: theme.textPrimary,
      ),
    );
  }

  // Shared Glass TextField Component
  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required DayCycleTheme theme,
    TextInputType keyboardType = TextInputType.text,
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
                style: GoogleFonts.plusJakartaSans(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(icon, color: theme.accentColor),
                  hintText: hint,
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: theme.textSecondary.withValues(alpha: 0.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: theme.accentColor, width: 1.5),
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

  // Date Picker Field
  Widget _buildDatePickerField(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;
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
              firstDate: DateTime(2000),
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
                  border: Border.all(color: theme.glassBorderColor, width: 0.8),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.calendar_month_rounded, color: theme.accentColor),
                    const SizedBox(width: 12),
                    Text(
                      _selectedDate == null
                          ? l10n.selectDate
                          : DateFormat('dd MMMM yyyy, HH:mm').format(_selectedDate!),
                      style: GoogleFonts.plusJakartaSans(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 4. Bottom Navigation & Primary Action Button
  Widget _buildBottomNavigation(DayCycleTheme theme) {
    final l10n = AppLocalizations.of(context)!;
    final bool isLastStep = _currentStep == _totalSteps - 1;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: <Widget>[
            if (_currentStep > 0)
              IconButton(
                onPressed: _previousStep,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: theme.textPrimary,
                tooltip: "Geri",
              )
            else
              const SizedBox(width: 48),

            const SizedBox(width: 12),

            Expanded(
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      theme.accentColor,
                      theme.accentColor.withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: theme.accentColor.withValues(alpha: 0.35),
                      blurRadius: 12,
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
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0F172A)),
                          ),
                        )
                      : Text(
                          isLastStep ? l10n.buttonGetStarted : l10n.buttonContinue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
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
