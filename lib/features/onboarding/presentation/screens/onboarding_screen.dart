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
  
  final TextEditingController _countController = TextEditingController();
  final TextEditingController _packSizeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _yearsController = TextEditingController();

  int _currentStep = 0;
  final int _totalSteps = 6;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _appearanceController.dispose();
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
    
    if (_currentStep > 0 && _currentStep < 5) {
      final List<TextEditingController> controllers = <TextEditingController>[_countController, _packSizeController, _yearsController, _priceController];
      if (controllers[_currentStep - 1].text.isEmpty) {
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1490730141103-6cac27aaab94?q=80&w=1920&auto=format&fit=crop',
              fit: BoxFit.cover,
              errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) => Container(color: const Color(0xFF0D1B2A)),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.black.withValues(alpha: 0.4),
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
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
                              child: KeyedSubtree(
                                key: ValueKey<int>(_currentStep),
                                child: _buildHeader(l10n, theme),
                              ),
                            ),
                            const SizedBox(height: 60),
                            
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
                                child: _buildCurrentQuestion(l10n, theme),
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
                        IconButton(
                          onPressed: _previousStep,
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 24),
                        )
                      else
                        const SizedBox(width: 48),
                      
                      const SizedBox(width: 12),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _buildSubmitButton(l10n, theme),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentQuestion(AppLocalizations l10n, ThemeData theme) {
    switch (_currentStep) {
      case 0:
        return _buildStepLayout(
          question: "Hangi tarihte bırakmaya karar verdiniz?",
          input: _buildDatePicker(l10n, theme),
        );
      case 1:
        return _buildStepLayout(
          question: "Günde kaç adet sigara içiyordunuz?",
          input: _buildStepInput(
            controller: _countController,
            icon: Icons.smoking_rooms_rounded,
          ),
        );
      case 2:
        return _buildStepLayout(
          question: "Bir pakette kaç adet sigara var?",
          input: _buildStepInput(
            controller: _packSizeController,
            icon: Icons.inventory_2_rounded,
          ),
        );
      case 3:
        return _buildStepLayout(
          question: "Kaç yıldır sigara kullanıyorsunuz?",
          input: _buildStepInput(
            controller: _yearsController,
            icon: Icons.history_rounded,
            onSecondaryAction: () async {
              final DateTime? date = await showDatePicker(
                context: context,
                initialDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
                firstDate: DateTime(1950),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                final int years = DateTime.now().year - date.year;
                _yearsController.text = years.toString();
              }
            },
          ),
        );
      case 4:
        final String currencySymbol = NumberFormat.simpleCurrency(
          locale: Localizations.localeOf(context).toString(),
        ).currencySymbol;
        return _buildStepLayout(
          question: "Bir paketin güncel fiyatı nedir?",
          input: _buildStepInput(
            controller: _priceController,
            icon: Icons.payments_rounded,
            suffixText: currencySymbol,
          ),
        );
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              "Her şey hazır! Özgürlüğüne giden bu yolda yanındayız.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 48),
            Center(
              child: Column(
                children: <Widget>[
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1500),
                    builder: (BuildContext context, double value, Widget? child) {
                      return ShaderMask(
                        shaderCallback: (Rect bounds) => const LinearGradient(
                          colors: <Color>[Colors.white, Color(0xFFB5C92B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        child: Text(
                          ":(:",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 80, // Increased from 64
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -4,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Karar Senin...",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFB5C92B),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStepLayout({required String question, required Widget input}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          question,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 24),
        input,
      ],
    );
  }

  Widget _buildStepInput({
    required TextEditingController controller,
    required IconData icon,
    VoidCallback? onSecondaryAction,
    String? suffixText,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: "0",
                    hintStyle: const TextStyle(color: Colors.white12),
                    filled: false,
                    suffixText: suffixText,
                    suffixStyle: GoogleFonts.plusJakartaSans(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (onSecondaryAction != null)
                IconButton(
                  onPressed: onSecondaryAction,
                  icon: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 24),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(AppLocalizations l10n, ThemeData theme) {
    return InkWell(
      onTap: () async {
        HapticFeedback.mediumImpact();
        final DateTime? date = await showDatePicker(
          context: context,
          initialDate: _selectedDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now().add(const Duration(days: 1)),
          builder: (BuildContext context, Widget? child) => Theme(
            data: theme.copyWith(
              colorScheme: theme.colorScheme.copyWith(
                primary: const Color(0xFF38B273),
              ),
            ),
            child: child!,
          ),
        );
        
        if (date != null && mounted) {
          final TimeOfDay? time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(_selectedDate ?? DateTime.now()),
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
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.calendar_today_rounded, color: Colors.white.withValues(alpha: 0.8), size: 28),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _selectedDate == null 
                      ? "Tarih Seçin"
                      : DateFormat('dd MMMM yyyy, HH:mm').format(_selectedDate!),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(AppLocalizations l10n, ThemeData theme) {
    final bool isLastStep = _currentStep == _totalSteps - 1;
    
    return GestureDetector(
      onTap: _isLoading ? null : _nextStep,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: _isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          isLastStep ? l10n.startJourneyButton.toUpperCase() : "İLERLE",
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isLastStep ? Icons.rocket_launch_rounded : Icons.arrow_forward_ios_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, ThemeData theme) {
    if (_currentStep == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.only(left: 20),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Color(0xFFB5C92B),
                  width: 4,
                ),
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w500,
                ),
                children: <InlineSpan>[
                  const TextSpan(text: "Hiç kimse geriye gidip, "),
                  const TextSpan(
                    text: "yeni bir başlangıç",
                    style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white70),
                  ),
                  const TextSpan(text: " yapamaz; ama bugün, şu anda "),
                  TextSpan(
                    text: "YENİ BİR SON",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFB5C92B),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const TextSpan(text: " yapıp "),
                  TextSpan(
                    text: "yeniden başlayabilirsin.",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF38B273),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_currentStep == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.only(left: 20),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Color(0xFF38B273),
                  width: 4,
                ),
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w500,
                ),
                children: <InlineSpan>[
                  const TextSpan(text: "Yapabileceğin "),
                  TextSpan(
                    text: "en büyük hata",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFB5C92B),
                    ),
                  ),
                  const TextSpan(text: ", "),
                  TextSpan(
                    text: "YAPAMAYACAĞINI",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF38B273),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const TextSpan(text: " düşünmektir."),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_currentStep == 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.only(left: 20),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Color(0xFFB5C92B),
                  width: 4,
                ),
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w500,
                ),
                children: <InlineSpan>[
                  const TextSpan(text: "Öne geçmenin "),
                  TextSpan(
                    text: "SIRRI",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFB5C92B),
                    ),
                  ),
                  const TextSpan(text: " sadece "),
                  TextSpan(
                    text: "BAŞLAMAKTIR.",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF38B273),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_currentStep == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.only(left: 20),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Color(0xFF38B273),
                  width: 4,
                ),
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w500,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: "NEGATİF",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFB5C92B),
                    ),
                  ),
                  const TextSpan(text: " bir zihin sana asla "),
                  TextSpan(
                    text: "POZİTİF",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF38B273),
                    ),
                  ),
                  const TextSpan(text: " bir hayat vermez."),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_currentStep == 4) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.only(left: 20),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Color(0xFFB5C92B),
                  width: 4,
                ),
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w500,
                ),
                children: <InlineSpan>[
                  const TextSpan(text: "Başarabilirsin, başarmalısın, ve bu adımı atacak kadar "),
                  TextSpan(
                    text: "CESURSAN",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFB5C92B),
                    ),
                  ),
                  const TextSpan(text: ", "),
                  TextSpan(
                    text: "BAŞARACAKSIN.",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF38B273),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_currentStep == 5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "Yeni Bir Başlangıç,\nYeni Bir Yolculuk",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 60,
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFB5C92B), Color(0xFF38B273)],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Artık hazırsın. Kendi hikayeni yazmaya ve özgürlüğünü geri almaya sadece bir adım uzaktasın.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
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
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 60,
          height: 6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFFB5C92B), Color(0xFF38B273)],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.onboardingSubtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            color: Colors.white.withValues(alpha: 0.9),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
