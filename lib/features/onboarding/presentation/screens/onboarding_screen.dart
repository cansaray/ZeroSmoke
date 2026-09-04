import 'dart:async';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/database/firestore_service.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../../../dashboard/domain/models/user_stats.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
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
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _countController = TextEditingController();
  final TextEditingController _packSizeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _yearsController = TextEditingController();

  int _currentStep = 0;
  final int _totalSteps = 7;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Prefill name if user already has display name
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final User? user = ref.read(currentUserProvider);
        if (user?.displayName != null && user!.displayName!.isNotEmpty) {
          _nameController.text = user.displayName!;
        }
      } catch (_) {
        // Safe fallback for test environments without Firebase
      }
    });
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    _pulseController.dispose();
    _nameController.dispose();
    _countController.dispose();
    _packSizeController.dispose();
    _priceController.dispose();
    _yearsController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0 && _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen önce bir tarih seçin"), backgroundColor: Colors.orange),
      );
      return;
    }

    if (_currentStep == 1 && _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen adınızı ve soyadınızı girin"), backgroundColor: Colors.orange),
      );
      return;
    }
    
    if (_currentStep > 1 && _currentStep < 6) {
      final List<TextEditingController> controllers = <TextEditingController>[
        _countController,
        _packSizeController,
        _yearsController,
        _priceController,
      ];
      if (controllers[_currentStep - 2].text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lütfen geçerli bir değer girin"), backgroundColor: Colors.orange),
        );
        return;
      }
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      HapticFeedback.lightImpact();
    } else if (_currentStep == _totalSteps - 1) {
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
    if (_selectedDate == null) return;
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
      
      final UserStats stats = UserStats()
        ..uid = user?.uid
        ..quitDate = _selectedDate!
        ..dailyConsumption = int.tryParse(_countController.text) ?? 20
        ..cigarettesInPacket = int.tryParse(_packSizeController.text) ?? 20
        ..packetCost = double.tryParse(_priceController.text) ?? 60.0
        ..yearsSmoked = int.tryParse(_yearsController.text) ?? 5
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
            content: Text(AppLocalizations.of(context)!.errorSavingData(e.toString())), 
            backgroundColor: Colors.red
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildPickerTheme(
    BuildContext context,
    Widget? child,
    bool isLightGlobal,
    Color accentColor,
    ThemeData theme,
  ) {
    final bool isDark = !isLightGlobal;
    final Color dialogBg = isDark ? const Color(0xFF16202C) : const Color(0xFFF4F6F8);
    final Color surfaceBg = isDark ? const Color(0xFF1E2C3A) : Colors.white;
    final Color onSurfaceText = isDark ? Colors.white : const Color(0xFF1A1A1A);

    return Theme(
      data: theme.copyWith(
        colorScheme: isDark
            ? ColorScheme.dark(
                primary: accentColor,
                onPrimary: const Color(0xFF0D1B2A),
                surface: surfaceBg,
                onSurface: onSurfaceText,
                secondary: accentColor,
              )
            : ColorScheme.light(
                primary: accentColor == Colors.amberAccent ? Colors.orange.shade800 : const Color(0xFF00838F),
                surface: surfaceBg,
                onSurface: onSurfaceText,
                secondary: accentColor,
              ),
        dialogTheme: DialogThemeData(
          backgroundColor: dialogBg,
          elevation: 24,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(
              color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.1),
              width: 0.8,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: isDark ? accentColor : (accentColor == Colors.amberAccent ? Colors.orange.shade800 : const Color(0xFF00838F)),
            textStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
      child: child!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final isMaster = ref.watch(isMasterThemeEnabledProvider);

    final int hour = DateTime.now().hour;
    final bool isLightGlobal = hour >= 6 && hour < 18;

    final Color textColor = isLightGlobal ? const Color(0xFF1A1A1A) : Colors.white;
    final Color subtitleColor = isLightGlobal ? Colors.black87 : Colors.white70;
    final Color hintColor = isLightGlobal ? Colors.black45 : Colors.white54;
    final Color glassFill = isLightGlobal ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.08);
    final Color glassBorderColor = isLightGlobal ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.15);
    final Color accentColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);

    return DynamicBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 600),
                            transitionBuilder: (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.0, 0.15),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                                  child: child,
                                ),
                              );
                            },
                            child: KeyedSubtree(
                              key: ValueKey<int>(_currentStep),
                              child: _buildHeader(l10n, theme, textColor, isMaster),
                            ),
                          ),
                          const SizedBox(height: 50),
                          
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 500),
                            transitionBuilder: (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.1, 0),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: KeyedSubtree(
                              key: ValueKey<int>(_currentStep),
                              child: _buildCurrentQuestion(
                                l10n,
                                theme,
                                textColor,
                                subtitleColor,
                                hintColor,
                                glassFill,
                                glassBorderColor,
                                isLightGlobal,
                                accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Row(
                  children: <Widget>[
                    if (_currentStep > 0)
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _previousStep,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 22),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 48),
                    
                    const SizedBox(width: 12),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _buildSubmitButton(
                          l10n,
                          theme,
                          textColor,
                          glassFill,
                          glassBorderColor,
                          accentColor,
                          isMaster,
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
    );
  }

  Widget _buildCurrentQuestion(
    AppLocalizations l10n,
    ThemeData theme,
    Color textColor,
    Color subtitleColor,
    Color hintColor,
    Color glassFill,
    Color glassBorderColor,
    bool isLightGlobal,
    Color accentColor,
  ) {
    switch (_currentStep) {
      case 0:
        return _buildStepLayout(
          question: "Hangi tarihte bırakmaya karar verdiniz?",
          textColor: textColor,
          input: _buildDatePicker(
            l10n,
            theme,
            textColor,
            glassFill,
            glassBorderColor,
            isLightGlobal,
            accentColor,
          ),
        );
      case 1:
        return _buildStepLayout(
          question: "Adınız ve Soyadınız?",
          textColor: textColor,
          input: _buildTextInputField(
            controller: _nameController,
            icon: Icons.person_outline_rounded,
            hint: "Örn. Kadir Can",
            textColor: textColor,
            hintColor: hintColor,
            glassFill: glassFill,
            glassBorderColor: glassBorderColor,
            textCapitalization: TextCapitalization.words,
            keyboardType: TextInputType.name,
          ),
        );
      case 2:
        return _buildStepLayout(
          question: "Günde kaç adet sigara içiyordunuz?",
          textColor: textColor,
          input: _buildTextInputField(
            controller: _countController,
            icon: Icons.smoking_rooms_rounded,
            hint: "0",
            textColor: textColor,
            hintColor: hintColor,
            glassFill: glassFill,
            glassBorderColor: glassBorderColor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        );
      case 3:
        return _buildStepLayout(
          question: "Bir pakette kaç adet sigara var?",
          textColor: textColor,
          input: _buildTextInputField(
            controller: _packSizeController,
            icon: Icons.inventory_2_rounded,
            hint: "0",
            textColor: textColor,
            hintColor: hintColor,
            glassFill: glassFill,
            glassBorderColor: glassBorderColor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        );
      case 4:
        return _buildStepLayout(
          question: "Kaç yıldır sigara kullanıyorsunuz?",
          textColor: textColor,
          input: _buildTextInputField(
            controller: _yearsController,
            icon: Icons.history_rounded,
            hint: "0",
            textColor: textColor,
            hintColor: hintColor,
            glassFill: glassFill,
            glassBorderColor: glassBorderColor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onSecondaryAction: () async {
              final DateTime? date = await showDatePicker(
                context: context,
                initialDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
                firstDate: DateTime(1950),
                lastDate: DateTime.now(),
                builder: (context, child) => _buildPickerTheme(context, child, isLightGlobal, accentColor, theme),
              );
              if (date != null) {
                final int years = DateTime.now().year - date.year;
                _yearsController.text = years.toString();
              }
            },
          ),
        );
      case 5:
        final String currencySymbol = NumberFormat.simpleCurrency(
          locale: Localizations.localeOf(context).toString(),
        ).currencySymbol;
        return _buildStepLayout(
          question: "Bir paketin güncel fiyatı nedir?",
          textColor: textColor,
          input: _buildTextInputField(
            controller: _priceController,
            icon: Icons.payments_rounded,
            hint: "0",
            textColor: textColor,
            hintColor: hintColor,
            glassFill: glassFill,
            glassBorderColor: glassBorderColor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            suffixText: currencySymbol,
          ),
        );
      case 6:
        return ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: BoxDecoration(
                color: glassFill,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: glassBorderColor,
                  width: 0.8,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: <Widget>[
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1500),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double value, Widget? child) {
                      return Transform.scale(
                        scale: 0.88 + (value * 0.12),
                        child: ShaderMask(
                          shaderCallback: (Rect bounds) => LinearGradient(
                            colors: <Color>[textColor, accentColor],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds),
                          child: Icon(
                            Icons.air_rounded,
                            size: 76,
                            color: textColor,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    "Dumanı Dağıt, Renkleri Yaşa.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Gri alışkanlıkları geride bırak; artık dumanı dağıtma, iradeni çelikleştirme ve yaşamın canlı renklerini yeniden keşfetme zamanı. Özgürlüğe giden bu yolda irade ve sabır ile yazacağın bu hikayede ilk zaferini kazanmaya hazırsın.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: subtitleColor,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStepLayout({
    required String question,
    required Widget input,
    required Color textColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          question,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: textColor,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 24),
        input,
      ],
    );
  }

  Widget _buildTextInputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required Color textColor,
    required Color hintColor,
    required Color glassFill,
    required Color glassBorderColor,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    VoidCallback? onSecondaryAction,
    String? suffixText,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, color: textColor.withOpacity(0.85), size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: keyboardType,
                  textCapitalization: textCapitalization,
                  style: GoogleFonts.plusJakartaSans(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  cursorColor: textColor,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: hint,
                    hintStyle: GoogleFonts.plusJakartaSans(
                      color: hintColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                    filled: false,
                    suffixText: suffixText,
                    suffixStyle: GoogleFonts.plusJakartaSans(
                      color: textColor.withOpacity(0.7),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (onSecondaryAction != null)
                IconButton(
                  onPressed: onSecondaryAction,
                  icon: Icon(Icons.calendar_month_rounded, color: textColor, size: 24),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(
    AppLocalizations l10n,
    ThemeData theme,
    Color textColor,
    Color glassFill,
    Color glassBorderColor,
    bool isLightGlobal,
    Color accentColor,
  ) {
    return InkWell(
      onTap: () async {
        HapticFeedback.mediumImpact();
        final DateTime? date = await showDatePicker(
          context: context,
          initialDate: _selectedDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now().add(const Duration(days: 1)),
          builder: (BuildContext context, Widget? child) =>
              _buildPickerTheme(context, child, isLightGlobal, accentColor, theme),
        );
        
        if (date != null && mounted) {
          final TimeOfDay? time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(_selectedDate ?? DateTime.now()),
            builder: (BuildContext context, Widget? child) =>
                _buildPickerTheme(context, child, isLightGlobal, accentColor, theme),
          );
          
          if (time != null) {
            setState(() {
              _selectedDate = DateTime(
                date.year,
                date.month,
                date.day,
                time.hour,
                time.minute,
              );
            });
          }
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: glassFill,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: glassBorderColor, width: 0.8),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.calendar_today_rounded, color: textColor.withOpacity(0.85), size: 28),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _selectedDate == null 
                      ? "Tarih ve Saat Seçin"
                      : DateFormat('dd MMMM yyyy, HH:mm').format(_selectedDate!),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(Icons.edit_calendar_rounded, color: accentColor, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(
    AppLocalizations l10n,
    ThemeData theme,
    Color textColor,
    Color glassFill,
    Color glassBorderColor,
    Color accentColor,
    bool isMaster,
  ) {
    final bool isLastStep = _currentStep == _totalSteps - 1;
    final List<Color> buttonGradient = isMaster
        ? <Color>[Colors.amberAccent, Colors.orangeAccent]
        : <Color>[const Color(0xFFB5C92B), const Color(0xFF38B273)];
    
    return GestureDetector(
      onTap: _isLoading ? null : _nextStep,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? child) {
          final double pulseGlow = isLastStep
              ? 0.35 + (value * 0.20)
              : 0.35;

          return ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(
                  horizontal: isLastStep ? 26 : 24,
                  vertical: isLastStep ? 16 : 14,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: buttonGradient,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: accentColor.withValues(alpha: pulseGlow),
                      blurRadius: isLastStep ? 20 : 14,
                      spreadRadius: isLastStep ? 2 : 0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Color(0xFF0D1B2A), strokeWidth: 2.5),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              isLastStep ? "Dumanı Dağıt, Başla" : "İLERLE",
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFF0D1B2A),
                                fontWeight: FontWeight.w900,
                                fontSize: isLastStep ? 16 : 15,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isLastStep ? Icons.rocket_launch_rounded : Icons.arrow_forward_ios_rounded,
                            color: const Color(0xFF0D1B2A),
                            size: 18,
                          ),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPosterBanner({
    required Color accentColor,
    required InlineSpan textSpan,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScaleTransition(
              scale: _pulseAnimation,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      accentColor,
                      accentColor.withOpacity(0.4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withOpacity(0.95),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: RichText(
                text: textSpan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, ThemeData theme, Color textColor, bool isMaster) {
    if (_currentStep == 0) {
      final Color accent = isMaster ? Colors.amberAccent : const Color(0xFFB5C92B);
      final TextStyle baseStyle = GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 1.35,
        color: Colors.white,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
        ],
      );

      return _buildPosterBanner(
        accentColor: accent,
        textSpan: TextSpan(
          style: baseStyle,
          children: <InlineSpan>[
            const TextSpan(text: "Hiç kimse geriye gidip, "),
            TextSpan(
              text: "yeni bir başlangıç",
              style: GoogleFonts.outfit(
                fontSize: 25,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF00E5FF),
              ),
            ),
            const TextSpan(text: " yapamaz; ama bugün, şu anda "),
            TextSpan(
              text: "YENİ BİR SON",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 29,
                fontWeight: FontWeight.w900,
                color: isMaster ? Colors.amberAccent : const Color(0xFFB5C92B),
                letterSpacing: 0.8,
              ),
            ),
            const TextSpan(text: " yapıp "),
            TextSpan(
              text: "yeniden başlayabilirsin.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 29,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF38B273),
              ),
            ),
          ],
        ),
      );
    }

    if (_currentStep == 1) {
      final Color accent = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);
      final TextStyle baseStyle = GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 1.35,
        color: Colors.white,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
        ],
      );

      return _buildPosterBanner(
        accentColor: accent,
        textSpan: TextSpan(
          style: baseStyle,
          children: <InlineSpan>[
            const TextSpan(text: "Güçlü bir yolculuk, "),
            TextSpan(
              text: "KENDİNE VERDİĞİN İSİMLE",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: isMaster ? Colors.amberAccent : const Color(0xFF00E5FF),
                letterSpacing: 0.8,
              ),
            ),
            const TextSpan(text: " ve kararlılıkla başlar."),
          ],
        ),
      );
    }

    if (_currentStep == 2) {
      const Color accent = Color(0xFF38B273);
      final TextStyle baseStyle = GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 1.35,
        color: Colors.white,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
        ],
      );

      return _buildPosterBanner(
        accentColor: accent,
        textSpan: TextSpan(
          style: baseStyle,
          children: <InlineSpan>[
            const TextSpan(text: "Yapabileceğin "),
            TextSpan(
              text: "en büyük hata",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFB5C92B),
              ),
            ),
            const TextSpan(text: ", "),
            TextSpan(
              text: "YAPAMAYACAĞINI",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF38B273),
                letterSpacing: 1.2,
              ),
            ),
            const TextSpan(text: " düşünmektir."),
          ],
        ),
      );
    }

    if (_currentStep == 3) {
      final Color accent = isMaster ? Colors.amberAccent : const Color(0xFFB5C92B);
      final TextStyle baseStyle = GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 1.35,
        color: Colors.white,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
        ],
      );

      return _buildPosterBanner(
        accentColor: accent,
        textSpan: TextSpan(
          style: baseStyle,
          children: <InlineSpan>[
            const TextSpan(text: "Öne geçmenin "),
            TextSpan(
              text: "SIRRI",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: isMaster ? Colors.amberAccent : const Color(0xFFB5C92B),
                letterSpacing: 1.0,
              ),
            ),
            const TextSpan(text: " sadece "),
            TextSpan(
              text: "BAŞLAMAKTIR.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF38B273),
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      );
    }

    if (_currentStep == 4) {
      final Color accent = isMaster ? Colors.amberAccent : const Color(0xFFB5C92B);
      final TextStyle baseStyle = GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 1.35,
        color: Colors.white,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
        ],
      );

      return _buildPosterBanner(
        accentColor: accent,
        textSpan: TextSpan(
          style: baseStyle,
          children: <InlineSpan>[
            TextSpan(
              text: "NEGATİF",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: isMaster ? Colors.amberAccent : const Color(0xFFB5C92B),
                letterSpacing: 0.8,
                shadows: const [
                  Shadow(
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            const TextSpan(text: " bir zihin sana asla "),
            TextSpan(
              text: "POZİTİF",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF00E5FF),
                letterSpacing: 0.8,
                shadows: const [
                  Shadow(
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            const TextSpan(text: " bir hayat vermez."),
          ],
        ),
      );
    }

    if (_currentStep == 5) {
      final Color accent = isMaster ? Colors.amberAccent : const Color(0xFFB5C92B);
      final TextStyle baseStyle = GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 1.35,
        color: Colors.white,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
        ],
      );

      return _buildPosterBanner(
        accentColor: accent,
        textSpan: TextSpan(
          style: baseStyle,
          children: <InlineSpan>[
            const TextSpan(text: "Başarabilirsin, başarmalısın, ve bu adımı atacak kadar "),
            TextSpan(
              text: "CESURSAN",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 29,
                fontWeight: FontWeight.w900,
                color: isMaster ? Colors.amberAccent : const Color(0xFFB5C92B),
                letterSpacing: 0.8,
              ),
            ),
            const TextSpan(text: ", "),
            TextSpan(
              text: "BAŞARACAKSIN.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF38B273),
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      );
    }

    if (_currentStep == 6) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "Yeni Bir Başlangıç,\nYeni Bir Yolculuk",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: textColor,
              height: 1.15,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 60,
            height: 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: LinearGradient(
                colors: isMaster
                    ? <Color>[Colors.amberAccent, Colors.orangeAccent]
                    : <Color>[const Color(0xFFB5C92B), const Color(0xFF38B273)],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.onboardingTitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 38,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 60,
          height: 6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: LinearGradient(
              colors: isMaster
                  ? <Color>[Colors.amberAccent, Colors.orangeAccent]
                  : <Color>[const Color(0xFFB5C92B), const Color(0xFF38B273)],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.onboardingSubtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            color: textColor.withOpacity(0.9),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
