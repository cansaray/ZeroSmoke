import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
                "Geçersiz Bırakma Tarihi",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: Text(
            "Sigara bırakma tarihi ve saati gelecek bir zaman olamaz. Lütfen bugünü veya geçmiş bir tarihi seçiniz.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "TAMAM",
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
                "Hatalı Bilgi Girişi",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: Text(
            "Günde içilen sigara, paket adedi ve paket fiyatı eksi veya 0 değerinde olamaz. Lütfen geçerli pozitif sayılar giriniz.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF8E9EB5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "TAMAM",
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
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0B0E14),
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
                _buildCard1HabitAndHistory(),
                const SizedBox(height: 16),

                // Card 2: Financial Settings
                _buildCard2FinancialSettings(),
                const SizedBox(height: 16),

                // Card 3: Psychology & Notification Strategy
                _buildCard3PsychologyAndMotivation(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildStickySaveButton(),
      ),
    );
  }

  /// 1. Card 1 - Habit & History (Tactical HUD Glass Panel)
  Widget _buildCard1HabitAndHistory() {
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
                "Alışkanlık & Geçmiş",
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
          _buildGlassDatePickerTile(),
          const SizedBox(height: 14),

          // Cigarettes Smoked Per Day & Cigarettes Per Pack
          Row(
            children: <Widget>[
              Expanded(
                child: _buildGlassInputTile(
                  label: "Günde İçilen",
                  controller: _dailyCountController,
                  icon: Icons.smoking_rooms_rounded,
                  hintText: "20",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGlassInputTile(
                  label: "Paketteki Adet",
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
            label: "Sigara Kullanım Süresi (Yıl)",
            controller: _yearsSmokedController,
            icon: Icons.history_toggle_off_rounded,
            hintText: "5",
          ),
        ],
      ),
    );
  }

  /// 2. Card 2 - Financial Settings (Tactical HUD Glass Panel)
  Widget _buildCard2FinancialSettings() {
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
                "Finansal Ayarlar",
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
            "Para Birimi",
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
            label: "Güncel Paket Fiyatı",
            controller: _packPriceController,
            icon: Icons.account_balance_wallet_rounded,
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
                color: const Color(0xFF8E9EB5),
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
            hintText: "5",
          ),
        ],
      ),
    );
  }

  /// 3. Card 3 - Psychology & Notification Strategy (Tactical HUD Glass Panel)
  Widget _buildCard3PsychologyAndMotivation() {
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
                "Psikoloji & Bildirim Stratejisi",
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
            "En Kritik Kriz Saatleriniz",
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
            "Ana Bırakma Motivasyonlarınız",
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
            label: "Kişisel Zafer Notunuz",
            controller: _motivationNoteController,
            icon: Icons.flag_rounded,
            hintText: "Kendinize verdiğiniz sözü buraya yazın...",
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
  Widget _buildStickySaveButton() {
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
                          ? const Row(
                              key: ValueKey('success'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(Icons.check_circle_rounded, size: 20, color: neonGreen),
                                SizedBox(width: 8),
                                Text(
                                  "Kaydedildi!",
                                  style: TextStyle(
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
                                      "Değişiklikleri Kaydet",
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

  Widget _buildGlassDatePickerTile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          "Sigara Bırakma Zamanı",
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
                    DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR').format(_selectedDate),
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
