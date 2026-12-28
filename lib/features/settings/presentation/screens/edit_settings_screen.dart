import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/currency_formatter.dart';

import '../../../../core/widgets/custom_app_bar.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../dashboard/domain/models/user_stats.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../../onboarding/presentation/screens/onboarding_translations.dart';

class EditSettingsScreen extends ConsumerStatefulWidget {
  const EditSettingsScreen({super.key});

  @override
  ConsumerState<EditSettingsScreen> createState() => _EditSettingsScreenState();
}

class _EditSettingsScreenState extends ConsumerState<EditSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  Timer? _debounceTimer;
  bool _isSaving = false;
  bool _isSavedSuccess = false;

  late DateTime _selectedDate;
  late TextEditingController _nameController;
  late TextEditingController _dailyCountController;
  late TextEditingController _packSizeController;
  late TextEditingController _packPriceController;
  late TextEditingController _timePerCigaretteController;
  late TextEditingController _yearsSmokedController;
  late TextEditingController _motivationNoteController;

  late String _selectedCurrency;
  Set<String> _selectedMotivations = <String>{'Sağlık'};
  Set<String> _selectedCrisisHours = <String>{'Sabah Kahvesi'};

  @override
  void initState() {
    super.initState();

    _selectedCurrency = CurrencyFormatter.activeSymbol;

    final DashboardState currentState = ref.read(dashboardNotifierProvider);
    final String currentName = ref.read(userDisplayNameProvider);
    _selectedDate = currentState.quitDate;
    _nameController = TextEditingController(
      text: currentName == 'Kullanıcı' ? '' : currentName,
    );
    _dailyCountController = TextEditingController(text: currentState.dailyCigaretteCount.toString());
    _packSizeController = TextEditingController(text: currentState.cigarettesPerPack.toString());
    _packPriceController = TextEditingController(text: currentState.packPrice.toString());
    _timePerCigaretteController = TextEditingController(text: currentState.minutesPerCigarette.toString());
    _yearsSmokedController = TextEditingController(text: currentState.yearsSmoked.toString());
    _motivationNoteController = TextEditingController(text: currentState.personalGoal);

    _loadSavedPreferences();
  }

  Future<void> _loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('user_full_name')?.trim();
    final savedMotivation = prefs.getString('user_main_motivation');
    final savedCrisis = prefs.getString('user_critical_crisis_hour');

    if (mounted) {
      setState(() {
        if (savedName != null && savedName.isNotEmpty) {
          _nameController.text = savedName;
        }
        if (savedMotivation != null && savedMotivation.isNotEmpty) {
          _selectedMotivations = savedMotivation.split(', ').toSet();
        }
        if (savedCrisis != null && savedCrisis.isNotEmpty) {
          _selectedCrisisHours = savedCrisis.split(', ').toSet();
        }
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _dailyCountController.dispose();
    _packSizeController.dispose();
    _packPriceController.dispose();
    _timePerCigaretteController.dispose();
    _yearsSmokedController.dispose();
    _motivationNoteController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    HapticFeedback.lightImpact();
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) => _datePickerTheme(child!),
    );

    if (date == null) return;

    if (!mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
      initialEntryMode: TimePickerEntryMode.input,
      builder: (BuildContext context, Widget? child) => _datePickerTheme(child!),
    );

    if (time == null) return;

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

  Widget _datePickerTheme(Widget child) {
    const Color tacticalCyan = Color(0xFF00D4FF);
    const Color darkSurface = Color(0xFF12161F);
    const Color pureDark = Color(0xFF0B0E14);

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.dark(
          primary: tacticalCyan,
          onPrimary: pureDark,
          surface: darkSurface,
          onSurface: Colors.white,
        ),
        dialogBackgroundColor: darkSurface,
        dialogTheme: DialogThemeData(
          backgroundColor: darkSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        datePickerTheme: DatePickerThemeData(
          backgroundColor: darkSurface,
          headerBackgroundColor: darkSurface,
          headerForegroundColor: tacticalCyan,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        timePickerTheme: TimePickerThemeData(
          backgroundColor: darkSurface,
          hourMinuteColor: pureDark,
          hourMinuteTextColor: Colors.white,
          dayPeriodColor: pureDark,
          dayPeriodTextColor: Colors.white,
          dialBackgroundColor: pureDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: tacticalCyan,
            textStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
      child: child,
    );
  }

  Future<void> _saveSettings() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isSaving) return;
    HapticFeedback.mediumImpact();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // 1. Validate Quit Date/Time - Cannot be in the future
    if (_selectedDate.isAfter(DateTime.now())) {
      setState(() => _isSaving = false);
      HapticFeedback.heavyImpact();
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF12161F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF9F1C), size: 24),
              const SizedBox(width: 8),
              Text(
                l10n.invalidDateTitle,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: Text(
            l10n.invalidDateBody,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.ok,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF00D4FF),
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    // 2. Validate Numerical Values - Must be positive
    final int dailyCount = int.tryParse(_dailyCountController.text) ?? 0;
    final int packSize = int.tryParse(_packSizeController.text) ?? 0;
    final double packPrice = double.tryParse(_packPriceController.text) ?? 0.0;
    final int yearsSmoked = int.tryParse(_yearsSmokedController.text) ?? 0;

    if (dailyCount <= 0 || packSize <= 0 || packPrice <= 0 || yearsSmoked < 0) {
      setState(() => _isSaving = false);
      HapticFeedback.heavyImpact();
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF12161F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
              const SizedBox(width: 8),
              Text(
                l10n.invalidInputsTitle,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: Text(
            l10n.invalidInputsBody,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.ok,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF00D4FF),
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 200), () async {
      try {
        final int timePerCigarette = int.tryParse(_timePerCigaretteController.text) ?? 5;
        final String motivationNote = _motivationNoteController.text.trim();

        final String motivationStr = _selectedMotivations.join(', ');
        final String crisisStr = _selectedCrisisHours.join(', ');

        // 1. Save to SharedPreferences & update reactive display name
        final String updatedName = _nameController.text.trim();
        if (updatedName.isNotEmpty) {
          await ref.read(userDisplayNameProvider.notifier).setDisplayName(updatedName);
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_main_motivation', motivationStr);
        await prefs.setString('user_critical_crisis_hour', crisisStr);
        await CurrencyFormatter.updateSymbol(_selectedCurrency);
        unawaited(
          NotificationService.scheduleCrisisHourNotifications(
            _selectedCrisisHours.toList(),
            isTurkish: ref.read(localeProvider).languageCode == 'tr',
          ),
        );

        // 2. Update DashboardState
        final DashboardState currentState = ref.read(dashboardNotifierProvider);
        final DashboardState updatedState = currentState.copyWith(
          quitDate: _selectedDate,
          dailyCigaretteCount: dailyCount,
          cigarettesPerPack: packSize,
          packPrice: packPrice,
          minutesPerCigarette: timePerCigarette,
          yearsSmoked: yearsSmoked,
          personalGoal: motivationNote,
        );
        ref.read(dashboardNotifierProvider.notifier).updateState(updatedState);

        // 3. Update UserStats in Isar & Firestore
        UserStats? stats = await ref.read(userStatsNotifierProvider.future);
        stats ??= UserStats();

        stats.quitDate = _selectedDate;
        stats.dailyConsumption = dailyCount;
        stats.cigarettesInPacket = packSize;
        stats.packetCost = packPrice;
        stats.yearsSmoked = yearsSmoked;
        stats.mainMotivation = motivationStr;
        stats.criticalCrisisHour = crisisStr;

        await ref.read(userStatsNotifierProvider.notifier).updateStats(stats);

        if (mounted) {
          setState(() {
            _isSaving = false;
            _isSavedSuccess = true;
          });
          HapticFeedback.mediumImpact();
          await Future.delayed(const Duration(milliseconds: 600));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.infoUpdatedSuccess),
                backgroundColor: Colors.green.shade800,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
            Navigator.pop(context);
          }
        }
      } catch (e) {
        debugPrint("Error saving settings: $e");
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0B0E14),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: l10n.quitInfoTitle,
          titleStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 95),
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                // Card 0: Profile Display Name
                _buildCard0ProfileName(),
                const SizedBox(height: 16),

                // Card 1: Habit & History
                _buildCard1HabitAndHistory(l10n),
                const SizedBox(height: 16),

                // Card 2: Financial Settings
                _buildCard2FinancialSettings(l10n),
                const SizedBox(height: 16),

                // Card 3: Psychology & Notification Strategy
                _buildCard3PsychologyAndMotivation(l10n),
                const SizedBox(height: 16),

                // Card 4: Danger Zone (Relapse / Reset Data Section)
                _buildDangerZoneSection(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildStickySaveButton(l10n),
      ),
    );
  }

  /// Card 4: Danger Zone (Relapse / Reset Data Section)
  Widget _buildDangerZoneSection() {
    final String langCode = ref.watch(localeProvider).languageCode;
    final bool isEn = langCode == 'en';
    const Color dangerRed = Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dangerRed.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dangerRed.withValues(alpha: 0.25),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.warning_amber_rounded, color: dangerRed, size: 20),
              const SizedBox(width: 8),
              Text(
                isEn ? "DANGER ZONE" : "TEHLİKELİ BÖLGE",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: dangerRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isEn
                ? "Use this option if you want to start over or reset your data after a slip-up."
                : "Yeniden başlamak veya bir kaçamak sonrası verilerini sıfırlamak istiyorsan bu seçeneği kullanabilirsin.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: const Color(0xFF8E9EB5),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),

          // "Sigara İçtim (Sıfırla)" Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: dangerRed,
              side: BorderSide(
                color: dangerRed.withValues(alpha: 0.5),
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: () => _showRelapseConfirmDialog(),
            icon: const Icon(Icons.restart_alt_rounded, size: 18, color: dangerRed),
            label: Text(
              isEn ? "I Smoked (Reset)" : "Sigara İçtim (Sıfırla)",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: dangerRed,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRelapseConfirmDialog() {
    HapticFeedback.heavyImpact();
    final String langCode = ref.read(localeProvider).languageCode;
    final bool isEn = langCode == 'en';
    const Color dangerRed = Color(0xFFEF4444);
    const Color safeGreen = Color(0xFF00E676);

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (BuildContext dialogContext) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  width: MediaQuery.of(dialogContext).size.width * 0.85,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B0E14).withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: dangerRed.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: dangerRed.withValues(alpha: 0.20),
                        blurRadius: 25,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Warning Icon
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dangerRed.withValues(alpha: 0.15),
                        ),
                        child: const Icon(
                          Icons.error_outline_rounded,
                          color: dangerRed,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Title
                      Text(
                        isEn ? "Reset All Progress?" : "Tüm Kazanımları Sıfırla?",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: dangerRed,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Body
                      Text(
                        isEn
                            ? "This action cannot be undone. All ranks, savings, and clean time macros earned so far will be reset. Are you sure you want to start fresh?"
                            : "Bu işlem geri alınamaz. Bugüne kadar kazandığın tüm rütbeler, tasarruflar ve temiz süre makroları sıfırlanacak. Yeni bir sayfa açmak istediğine emin misin?",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: const Color(0xFF8E9EB5),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Action Buttons
                      Row(
                        children: <Widget>[
                          // "İPTAL"
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: safeGreen,
                                side: BorderSide(
                                  color: safeGreen.withValues(alpha: 0.5),
                                  width: 1.0,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(
                                isEn ? "CANCEL" : "İPTAL",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: safeGreen,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // "EVET, SIFIRLA"
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dangerRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () async {
                                Navigator.pop(dialogContext);
                                await _executeResetAllProgress();
                              },
                              child: Text(
                                isEn ? "YES, RESET" : "EVET, SIFIRLA",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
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
      },
    );
  }

  Future<void> _executeResetAllProgress() async {
    HapticFeedback.heavyImpact();
    try {
      final DateTime now = DateTime.now();

      // 1. Reset SharedPreferences (Quit date & cleared medals)
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_quit_date', now.toIso8601String());
      await prefs.remove('celebrated_achievement_ids_v1');

      // 2. Update Isar & Firestore UserStats
      UserStats? stats = await ref.read(userStatsNotifierProvider.future);
      stats ??= UserStats();

      stats.quitDate = now;
      stats.totalVolumeSeconds = 0;
      stats.longestStreakDays = 0;
      stats.highestSavingsPR = 0.0;

      await ref.read(userStatsNotifierProvider.notifier).updateStats(stats);

      // 3. Update DashboardState Riverpod Notifier
      final DashboardState currentState = ref.read(dashboardNotifierProvider);
      final DashboardState updatedState = currentState.copyWith(
        quitDate: now,
      );
      ref.read(dashboardNotifierProvider.notifier).updateState(updatedState);

      // 4. Force invalidate stats providers to ensure full zero-state UI refresh across all tabs
      ref.invalidate(userStatsNotifierProvider);
      ref.invalidate(quitStatsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'reset_completed')),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );

        // Route directly back to main Dashboard
        Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
      }
    } catch (e) {
      debugPrint("Error resetting progress: $e");
    }
  }

  /// 0. Card 0 - Profile Display Name (Tactical HUD Glass Panel)
  Widget _buildCard0ProfileName() {
    final bool isEn = ref.watch(localeProvider).languageCode == 'en';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.person_outline_rounded, color: Color(0xFF00D4FF), size: 20),
              const SizedBox(width: 8),
              Text(
                isEn ? 'Profile' : 'Profil Bilgisi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            isEn ? 'Your Name' : 'Adınız / Hitap İsminiz',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            maxLength: 32,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            validator: (String? value) {
              if (value == null || value.trim().isEmpty) {
                return isEn ? 'Please enter your name' : 'Lütfen adınızı girin';
              }
              return null;
            },
            decoration: InputDecoration(
              counterText: '',
              hintText: isEn ? 'e.g. Alex' : 'Örn: Elif',
              hintStyle: GoogleFonts.plusJakartaSans(
                color: Colors.white30,
                fontSize: 14,
              ),
              prefixIcon: const Icon(Icons.badge_outlined, color: Color(0xFF8E9EB5), size: 20),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.03),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF00D4FF), width: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 1. Card 1 - Habit & History (Tactical HUD Glass Panel)
  Widget _buildCard1HabitAndHistory(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.history_rounded, color: Color(0xFF8E9EB5), size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.habitAndHistory,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quit Date/Time
          _buildGlassDatePickerTile(l10n),
          const SizedBox(height: 14),

          // Cigarettes Smoked Per Day & Cigarettes Per Pack
          Row(
            children: <Widget>[
              Expanded(
                child: _buildGlassInputTile(
                  label: l10n.dailySmokedLabel,
                  controller: _dailyCountController,
                  icon: Icons.smoking_rooms_rounded,
                  hintText: "20",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGlassInputTile(
                  label: l10n.packSizeInPackLabel,
                  controller: _packSizeController,
                  icon: Icons.inventory_2_rounded,
                  hintText: "20",
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Years Smoked
          _buildGlassInputTile(
            label: l10n.yearsSmokedLabelFull,
            controller: _yearsSmokedController,
            icon: Icons.history_toggle_off_rounded,
            hintText: "5",
          ),
        ],
      ),
    );
  }

  /// 2. Card 2 - Financial Settings (Tactical HUD Glass Panel)
  Widget _buildCard2FinancialSettings(AppLocalizations l10n) {
    final List<String> currencies = <String>['₺', '\$', '€', '£'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.payments_rounded, color: Color(0xFFFF9F1C), size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.financialSettings,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Currency Selector (Sleek connected SegmentedControl)
          Text(
            l10n.currencyLabel,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: currencies.asMap().entries.map((entry) {
                final String symbol = entry.value;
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
                        color: isSelected ? const Color(0xFFFF9F1C) : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        symbol,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.black : Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Current Pack Price
          _buildGlassInputTile(
            label: l10n.currentPackPriceLabel,
            controller: _packPriceController,
            icon: Icons.account_balance_wallet_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: "130.0",
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.financialNote,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: const Color(0xFF8E9EB5),
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Duration of Smoking One Cigarette (Min)
          _buildGlassInputTile(
            label: l10n.timePerCigaretteLabel,
            controller: _timePerCigaretteController,
            icon: Icons.timer_rounded,
            hintText: "5",
          ),
        ],
      ),
    );
  }

  /// 3. Card 3 - Psychology & Notification Strategy (Tactical HUD Glass Panel)
  Widget _buildCard3PsychologyAndMotivation(AppLocalizations l10n) {
    final String langCode = ref.watch(localeProvider).languageCode;
    final List<String> crisisHourOptions = <String>[
      l10n.crisisOptionMorningCoffee,
      l10n.crisisOptionAfterMeal,
      l10n.crisisOptionWorkStress,
      l10n.crisisOptionNight,
      OnboardingTranslations.get(langCode, 'crisis_social'),
      OnboardingTranslations.get(langCode, 'crisis_driving'),
      OnboardingTranslations.get(langCode, 'crisis_boredom'),
      OnboardingTranslations.get(langCode, 'crisis_tea_break'),
    ];

    final List<String> motivationOptions = <String>[
      l10n.motivationOptionHealth,
      l10n.motivationOptionSavings,
      l10n.motivationOptionFamily,
      l10n.motivationOptionPerformance,
      OnboardingTranslations.get(langCode, 'mot_freedom'),
      OnboardingTranslations.get(langCode, 'mot_skin'),
      OnboardingTranslations.get(langCode, 'mot_fresh'),
      OnboardingTranslations.get(langCode, 'mot_confidence'),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.psychology_rounded, color: Color(0xFF8E9EB5), size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.psychologyAndStrategy,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Most Critical Craving Time
          Text(
            l10n.criticalCrisisHoursLabel,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: crisisHourOptions.map((String item) {
              final bool isSelected = _selectedCrisisHours.contains(item);
              return _buildTacticalChip(
                label: item,
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      if (_selectedCrisisHours.length > 1) {
                        _selectedCrisisHours.remove(item);
                      }
                    } else {
                      _selectedCrisisHours.add(item);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // 2. Primary Quitting Motivation
          Text(
            l10n.primaryMotivationsLabel,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: motivationOptions.map((String item) {
              final bool isSelected = _selectedMotivations.contains(item);
              return _buildTacticalChip(
                label: item,
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      if (_selectedMotivations.length > 1) {
                        _selectedMotivations.remove(item);
                      }
                    } else {
                      _selectedMotivations.add(item);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // 3. Personal Victory Note
          _buildGlassMultiLineInputTile(
            label: l10n.personalVictoryNoteLabel,
            controller: _motivationNoteController,
            icon: Icons.flag_rounded,
            hintText: l10n.personalVictoryNoteHint,
          ),
        ],
      ),
    );
  }

  /// Tactical Chip Component with Neon Glow Effect
  Widget _buildTacticalChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const Color neonGreen = Color(0xFF00E676);
    const Color inactiveBorder = Color(0xFF334155);
    const Color inactiveText = Color(0xFF94A3B8);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F172A) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? neonGreen : inactiveBorder,
            width: isSelected ? 1.2 : 1.0,
          ),
          boxShadow: isSelected
              ? <BoxShadow>[
                  BoxShadow(
                    color: neonGreen.withValues(alpha: 0.20),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : inactiveText,
          ),
        ),
      ),
    );
  }

  /// Sticky Bottom Save Button (Tactical Neon Green Glass Button)
  Widget _buildStickySaveButton(AppLocalizations l10n) {
    const Color neonGreen = Color(0xFF00E676);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: neonGreen.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: neonGreen, width: 1.2),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: (_isSaving || _isSavedSuccess) ? null : _saveSettings,
                  borderRadius: BorderRadius.circular(16),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _isSavedSuccess
                          ? Row(
                              key: const ValueKey('success'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                const Icon(Icons.check_circle_rounded, size: 20, color: neonGreen),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.savedSuccess,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: neonGreen,
                                  ),
                                ),
                              ],
                            )
                          : _isSaving
                              ? const SizedBox(
                                  key: ValueKey('loading'),
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: neonGreen,
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : Row(
                                  key: const ValueKey('idle'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    const Icon(Icons.check_circle_outline_rounded, size: 20, color: neonGreen),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.saveChanges,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: neonGreen,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassDatePickerTile(AppLocalizations l10n) {
    final String activeLocale = Intl.getCurrentLocale();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.quitTimeLabel,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF8E9EB5),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _pickDateTime,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.calendar_today_rounded, color: Color(0xFF8E9EB5), size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    DateFormat('dd MMMM yyyy, HH:mm', activeLocale).format(_selectedDate),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(Icons.edit_calendar_rounded, color: Color(0xFF8E9EB5), size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassInputTile({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.number,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF8E9EB5),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          cursorColor: const Color(0xFF00E676),
          decoration: InputDecoration(
            filled: false,
            isDense: true,
            prefixIcon: Icon(icon, color: const Color(0xFF8E9EB5), size: 18),
            hintText: hintText,
            hintStyle: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF475569),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF00E676), width: 1.2),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassMultiLineInputTile({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF8E9EB5),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.multiline,
          maxLines: 3,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          cursorColor: const Color(0xFF00E676),
          decoration: InputDecoration(
            filled: false,
            isDense: true,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Icon(icon, color: const Color(0xFF8E9EB5), size: 18),
            ),
            hintText: hintText,
            hintStyle: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF475569),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF00E676), width: 1.2),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}
