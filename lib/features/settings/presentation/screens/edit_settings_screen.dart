import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../dashboard/domain/models/user_stats.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';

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
  late TextEditingController _dailyCountController;
  late TextEditingController _packSizeController;
  late TextEditingController _packPriceController;
  late TextEditingController _timePerCigaretteController;
  late TextEditingController _yearsSmokedController;
  late TextEditingController _motivationNoteController;

  String _selectedCurrency = '₺';
  Set<String> _selectedMotivations = <String>{'Sağlık'};
  Set<String> _selectedCrisisHours = <String>{'Sabah Kahvesi'};

  @override
  void initState() {
    super.initState();

    final DashboardState currentState = ref.read(dashboardNotifierProvider);
    _selectedDate = currentState.quitDate;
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
    final savedMotivation = prefs.getString('user_main_motivation');
    final savedCrisis = prefs.getString('user_critical_crisis_hour');

    if (mounted) {
      setState(() {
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
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) => _datePickerTheme(child!),
    );

    if (date == null) return;

    if (!mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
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
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.dark(
          primary: dayCycleTheme.accentColor,
        ),
      ),
      child: child,
    );
  }

  Future<void> _saveSettings() async {
    if (_isSaving) return;
    HapticFeedback.mediumImpact();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    // 1. Validate Quit Date/Time - Cannot be in the future
    if (_selectedDate.isAfter(DateTime.now())) {
      setState(() => _isSaving = false);
      HapticFeedback.heavyImpact();
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: dayCycleTheme.isLightPhase ? Colors.white : dayCycleTheme.topSkyColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: dayCycleTheme.glassBorderColor),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 24),
              const SizedBox(width: 8),
              Text(
                "Geçersiz Bırakma Tarihi",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: dayCycleTheme.textPrimary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: Text(
            "Sigara bırakma tarihi ve saati gelecek bir zaman olamaz. Lütfen bugünü veya geçmiş bir tarihi seçiniz.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: dayCycleTheme.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Tamam",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: dayCycleTheme.accentColor,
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
          backgroundColor: dayCycleTheme.isLightPhase ? Colors.white : dayCycleTheme.topSkyColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: dayCycleTheme.glassBorderColor),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
              const SizedBox(width: 8),
              Text(
                "Hatalı Bilgi Girişi",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: dayCycleTheme.textPrimary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: Text(
            "Günde içilen sigara, paket adedi ve paket fiyatı eksi veya 0 değerinde olamaz. Lütfen geçerli pozitif sayılar giriniz.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: dayCycleTheme.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Tamam",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: dayCycleTheme.accentColor,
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

        // 1. Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_main_motivation', motivationStr);
        await prefs.setString('user_critical_crisis_hour', crisisStr);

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
                content: const Text("Bilgileriniz başarıyla güncellendi! 🎉"),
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
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    return Container(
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
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const CustomAppBar(title: "Bırakma Bilgilerim"),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 95),
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                // Card 1: Habit & History
                _buildCard1HabitAndHistory(dayCycleTheme),
                const SizedBox(height: 16),

                // Card 2: Financial Settings
                _buildCard2FinancialSettings(dayCycleTheme),
                const SizedBox(height: 16),

                // Card 3: Psychology & Notification Strategy
                _buildCard3PsychologyAndMotivation(dayCycleTheme),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildStickySaveButton(dayCycleTheme),
      ),
    );
  }

  /// 2. Card 1 - Habit & History (Glassmorphism Card)
  Widget _buildCard1HabitAndHistory(DayCycleTheme theme) {
    final Color cardBg = theme.ambientColor.withValues(alpha: 0.15);
    final Color borderColor = theme.glassBorderColor;
    final Color titleColor = theme.isLightPhase ? const Color(0xFF0F172A) : theme.textPrimary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.history_rounded, color: theme.accentColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "Alışkanlık & Geçmiş",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quit Date/Time
              _buildGlassDatePickerTile(theme),
              const SizedBox(height: 14),

              // Cigarettes Smoked Per Day & Cigarettes Per Pack (Side by side)
              Row(
                children: <Widget>[
                  Expanded(
                    child: _buildGlassInputTile(
                      label: "Günde İçilen",
                      controller: _dailyCountController,
                      icon: Icons.smoking_rooms_rounded,
                      theme: theme,
                      hintText: "20",
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildGlassInputTile(
                      label: "Paketteki Adet",
                      controller: _packSizeController,
                      icon: Icons.inventory_2_rounded,
                      theme: theme,
                      hintText: "20",
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Years Smoked
              _buildGlassInputTile(
                label: "Sigara Kullanım Süresi (Yıl)",
                controller: _yearsSmokedController,
                icon: Icons.history_toggle_off_rounded,
                theme: theme,
                hintText: "5",
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 3. Card 2 - Financial Settings
  Widget _buildCard2FinancialSettings(DayCycleTheme theme) {
    final Color cardBg = theme.ambientColor.withValues(alpha: 0.15);
    final Color borderColor = theme.glassBorderColor;
    final Color titleColor = theme.isLightPhase ? const Color(0xFF0F172A) : theme.textPrimary;
    final List<String> currencies = <String>['₺', '\$', '€', '£'];

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.payments_rounded, color: theme.accentColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "Finansal Ayarlar",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Currency Selector (4 Pill Chips)
              Text(
                "Para Birimi",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: currencies.map((String symbol) {
                  final bool isSelected = _selectedCurrency == symbol;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Center(
                          child: Text(
                            symbol,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? Colors.black : theme.textPrimary,
                            ),
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (bool selected) {
                          if (selected) {
                            setState(() => _selectedCurrency = symbol);
                          }
                        },
                        selectedColor: theme.accentColor,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected ? theme.accentColor : theme.glassBorderColor,
                            width: isSelected ? 1.5 : 0.8,
                          ),
                        ),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Current Pack Price
              _buildGlassInputTile(
                label: "Güncel Paket Fiyatı",
                controller: _packPriceController,
                icon: Icons.account_balance_wallet_rounded,
                theme: theme,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                hintText: "130.0",
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  "💡 Güncellenen paket fiyatı bugünden itibaren tasarruf hesaplamalarına yansıtılacaktır.",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: theme.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Duration of Smoking One Cigarette (Min)
              _buildGlassInputTile(
                label: "Bir Sigara İçme Süresi (Dk)",
                controller: _timePerCigaretteController,
                icon: Icons.timer_rounded,
                theme: theme,
                hintText: "5",
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 4. Card 3 - Psychology & Notification Strategy
  Widget _buildCard3PsychologyAndMotivation(DayCycleTheme theme) {
    final Color cardBg = theme.ambientColor.withValues(alpha: 0.15);
    final Color borderColor = theme.glassBorderColor;
    final Color titleColor = theme.isLightPhase ? const Color(0xFF0F172A) : theme.textPrimary;

    final List<String> crisisHourOptions = <String>[
      'Sabah Kahvesi',
      'Yemek Sonrası',
      'İş Stresi',
      'Gece Yalnızlığı',
    ];

    final List<String> motivationOptions = <String>[
      'Sağlık',
      'Tasarruf',
      'Aile & Sevdiklerim',
      'Spor / Performans',
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Section Title
              Row(
                children: <Widget>[
                  Icon(Icons.psychology_rounded, color: theme.accentColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "Psikoloji & Bildirim Stratejisi",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. Most Critical Craving Time
              Text(
                "En Kritik Kriz Saatleriniz",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: crisisHourOptions.map((String item) {
                  final bool isSelected = _selectedCrisisHours.contains(item);
                  return FilterChip(
                    label: Text(
                      item,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? theme.accentColor : theme.textPrimary,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedCrisisHours.add(item);
                        } else {
                          if (_selectedCrisisHours.length > 1) {
                            _selectedCrisisHours.remove(item);
                          }
                        }
                      });
                    },
                    selectedColor: theme.accentColor.withValues(alpha: 0.20),
                    backgroundColor: Colors.white.withValues(alpha: 0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected ? theme.accentColor : theme.glassBorderColor,
                        width: isSelected ? 1.5 : 0.8,
                      ),
                    ),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // 2. Primary Quitting Motivation
              Text(
                "Ana Bırakma Motivasyonlarınız",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: motivationOptions.map((String item) {
                  final bool isSelected = _selectedMotivations.contains(item);
                  return FilterChip(
                    label: Text(
                      item,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? theme.accentColor : theme.textPrimary,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedMotivations.add(item);
                        } else {
                          if (_selectedMotivations.length > 1) {
                            _selectedMotivations.remove(item);
                          }
                        }
                      });
                    },
                    selectedColor: theme.accentColor.withValues(alpha: 0.20),
                    backgroundColor: Colors.white.withValues(alpha: 0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected ? theme.accentColor : theme.glassBorderColor,
                        width: isSelected ? 1.5 : 0.8,
                      ),
                    ),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // 3. Personal Victory Note
              _buildGlassMultiLineInputTile(
                label: "Kişisel Zafer Notunuz",
                controller: _motivationNoteController,
                icon: Icons.flag_rounded,
                theme: theme,
                hintText: "Kendinize verdiğiniz sözü buraya yazın...",
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 5. Sticky Bottom Save Button
  Widget _buildStickySaveButton(DayCycleTheme theme) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.accentColor.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                theme.accentColor,
                theme.accentColor.withValues(alpha: 0.80),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ElevatedButton(
            onPressed: (_isSaving || _isSavedSuccess) ? null : _saveSettings,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _isSavedSuccess
                  ? const Row(
                      key: ValueKey('success'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(Icons.check_circle_rounded, size: 22, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          "Kaydedildi!",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : _isSaving
                      ? const SizedBox(
                          key: ValueKey('loading'),
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          key: const ValueKey('idle'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(Icons.check_circle_outline_rounded, size: 20, color: Colors.white),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  "Değişiklikleri Kaydet",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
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

  Widget _buildGlassDatePickerTile(DayCycleTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          "Sigara Bırakma Zamanı",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickDateTime,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.glassBorderColor, width: 0.8),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.calendar_today_rounded, color: theme.accentColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR').format(_selectedDate),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: theme.isLightPhase ? const Color(0xFF0F172A) : theme.textPrimary,
                    ),
                  ),
                ),
                Icon(Icons.edit_calendar_rounded, color: theme.accentColor, size: 18),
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
    required DayCycleTheme theme,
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
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.glassBorderColor, width: 0.8),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: theme.isLightPhase ? const Color(0xFF0F172A) : theme.textPrimary,
            ),
            cursorColor: theme.accentColor,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: Icon(icon, color: theme.accentColor, size: 20),
              hintText: hintText,
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: theme.textSecondary.withValues(alpha: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: theme.accentColor, width: 1.5),
              ),
              enabledBorder: InputBorder.none,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassMultiLineInputTile({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required DayCycleTheme theme,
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
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.glassBorderColor, width: 0.8),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.multiline,
            maxLines: 3,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.isLightPhase ? const Color(0xFF0F172A) : theme.textPrimary,
            ),
            cursorColor: theme.accentColor,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Icon(icon, color: theme.accentColor, size: 20),
              ),
              hintText: hintText,
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: theme.textSecondary.withValues(alpha: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: theme.accentColor, width: 1.5),
              ),
              enabledBorder: InputBorder.none,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }
}
