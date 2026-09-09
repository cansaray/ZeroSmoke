import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class EditSettingsScreen extends ConsumerStatefulWidget {
  const EditSettingsScreen({super.key});

  @override
  ConsumerState<EditSettingsScreen> createState() => _EditSettingsScreenState();
}

class _EditSettingsScreenState extends ConsumerState<EditSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _selectedDate;
  late TextEditingController _dailyCountController;
  late TextEditingController _packSizeController;
  late TextEditingController _packPriceController;
  late TextEditingController _timePerCigaretteController;
  late TextEditingController _yearsSmokedController;

  String _selectedCurrency = '₺';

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
  }

  @override
  void dispose() {
    _dailyCountController.dispose();
    _packSizeController.dispose();
    _packPriceController.dispose();
    _timePerCigaretteController.dispose();
    _yearsSmokedController.dispose();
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                // Card 1: Habit & History
                _buildCard1HabitAndHistory(dayCycleTheme),
                const SizedBox(height: 16),

                // Card 2: Financial Settings
                _buildCard2FinancialSettings(dayCycleTheme),
              ],
            ),
          ),
        ),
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
}
