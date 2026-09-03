import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:local_auth/local_auth.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class EditSettingsScreen extends ConsumerStatefulWidget {
  const EditSettingsScreen({super.key});

  @override
  ConsumerState<EditSettingsScreen> createState() => _EditSettingsScreenState();
}

class _EditSettingsScreenState extends ConsumerState<EditSettingsScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;
  late final AnimationController _prismController;
  final LocalAuthentication _auth = LocalAuthentication();

  late DateTime _selectedDate;
  late TextEditingController _dailyCountController;
  late TextEditingController _packSizeController;
  late TextEditingController _packPriceController;
  late TextEditingController _timePerCigaretteController;
  late TextEditingController _yearsSmokedController;
  late TextEditingController _motivationNoteController;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _prismController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    final DashboardState currentState = ref.read(dashboardNotifierProvider);
    _selectedDate = currentState.quitDate;
    _dailyCountController = TextEditingController(text: currentState.dailyCigaretteCount.toString());
    _packSizeController = TextEditingController(text: currentState.cigarettesPerPack.toString());
    _packPriceController = TextEditingController(text: currentState.packPrice.toString());
    _timePerCigaretteController = TextEditingController(text: currentState.minutesPerCigarette.toString());
    _yearsSmokedController = TextEditingController(text: currentState.yearsSmoked.toString());
    _motivationNoteController = TextEditingController(text: currentState.personalGoal);
  }

  @override
  void dispose() {
    _prismController.dispose();
    _confettiController.dispose();
    _audioPlayer.dispose();
    _dailyCountController.dispose();
    _packSizeController.dispose();
    _packPriceController.dispose();
    _timePerCigaretteController.dispose();
    _yearsSmokedController.dispose();
    _motivationNoteController.dispose();
    super.dispose();
  }

  Future<void> _playFeedback() async {
    try {
      await _audioPlayer.play(AssetSource('audio/click.mp3'), volume: 0.3);
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> _pickDateTime() async {
    _playFeedback();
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
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
        ),
      ),
      child: child,
    );
  }

  Future<void> _saveSettings() async {
    _playFeedback();
    HapticFeedback.mediumImpact();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final DashboardState currentState = ref.read(dashboardNotifierProvider);

    if (_selectedDate != currentState.quitDate) {
      try {
        final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
        final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();

        if (canAuthenticate) {
          final bool didAuthenticate = await _auth.authenticate(
            localizedReason: 'Bırakma tarihini değiştirmek için kimliğinizi doğrulayın',
            options: const AuthenticationOptions(stickyAuth: true),
          );
          if (!didAuthenticate) return;
        }
      } catch (e) {
        debugPrint("Biometric error: $e");
      }
    }

    final int dailyCount = int.tryParse(_dailyCountController.text) ?? 20;
    final int packSize = int.tryParse(_packSizeController.text) ?? 20;
    final double packPrice = double.tryParse(_packPriceController.text) ?? 130.0;
    final int timePerCigarette = int.tryParse(_timePerCigaretteController.text) ?? 5;
    final int yearsSmoked = int.tryParse(_yearsSmokedController.text) ?? 5;
    final String motivationNote = _motivationNoteController.text.trim();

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

    _confettiController.play();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Bilgileriniz başarıyla güncellendi! 🎉"),
          backgroundColor: Colors.green.shade800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMaster = ref.watch(isMasterThemeEnabledProvider);
    final Color activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);

    final int hour = DateTime.now().hour;
    final bool isLightGlobal = hour >= 6 && hour < 18;

    final Color glassFill = isLightGlobal
        ? Colors.black.withOpacity(0.15)
        : Colors.white.withOpacity(0.08);

    final Color glassBorderColor = Colors.white.withOpacity(0.12);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const CustomAppBar(title: "Bırakma Bilgilerim"),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                sliver: SliverToBoxAdapter(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildHeader(activeColor),
                        const SizedBox(height: 28),

                        _buildGlassDatePickerCard(
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                        ),
                        const SizedBox(height: 14),

                        _buildGlassInputCard(
                          label: "Günde İçilen Sigara Sayısı",
                          controller: _dailyCountController,
                          icon: Icons.smoke_free_rounded,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                        ),
                        const SizedBox(height: 14),

                        _buildGlassInputCard(
                          label: "Paketteki Sigara Sayısı",
                          controller: _packSizeController,
                          icon: Icons.inventory_2_rounded,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                        ),
                        const SizedBox(height: 14),

                        _buildGlassInputCard(
                          label: "Paketin Fiyatı (TL)",
                          controller: _packPriceController,
                          icon: Icons.account_balance_wallet_rounded,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                        ),
                        const SizedBox(height: 14),

                        _buildGlassInputCard(
                          label: "Bir Sigara İçme Süresi (Dk)",
                          controller: _timePerCigaretteController,
                          icon: Icons.timer_rounded,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                        ),
                        const SizedBox(height: 14),

                        _buildGlassInputCard(
                          label: "Sigara İçme Süresi (Yıl)",
                          controller: _yearsSmokedController,
                          icon: Icons.history_toggle_off_rounded,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                        ),
                        const SizedBox(height: 14),

                        _buildGlassInputCard(
                          label: "Kişisel Hedef / Motivasyon Notu",
                          controller: _motivationNoteController,
                          icon: Icons.flag_rounded,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          keyboardType: TextInputType.text,
                          isNumeric: false,
                          hintText: "Örn: Ailem için, daha sağlıklı bir yaşam...",
                        ),

                        const SizedBox(height: 36),

                        _buildSaveButton(activeColor, isMaster),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: [activeColor, Colors.white, Colors.greenAccent],
              numberOfParticles: 20,
              gravity: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Color activeColor) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _prismController,
          builder: (context, child) {
            final double v = _prismController.value;
            return ShaderMask(
              shaderCallback: (Rect bounds) => LinearGradient(
                colors: const <Color>[
                  Colors.white,
                  Color(0xFFFFD700),
                  Color(0xFF00E5FF),
                  Color(0xFF69F0AE),
                  Colors.white,
                ],
                stops: const <double>[0.0, 0.25, 0.5, 0.75, 1.0],
                begin: Alignment(-2.0 + (v * 4.0), -1.0),
                end: Alignment(-1.0 + (v * 4.0), 1.0),
              ).createShader(bounds),
              child: const Icon(Icons.air_rounded, size: 52, color: Colors.white),
            );
          },
        ),
        const SizedBox(height: 14),
        Text(
          "Dumanı Dağıt, Renkleri Yaşa",
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Dumanı dağıtmak ve renkleri yeniden yaşamak için yolculuğunu ve verilerini güncel tut.",
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: Colors.white70,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassDatePickerCard({
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: InkWell(
          onTap: _pickDateTime,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: glassFill,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: glassBorderColor, width: 0.8),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: activeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.calendar_today_rounded, color: activeColor, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "SİGARA BIRAKMA ZAMANI",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR').format(_selectedDate),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.edit_calendar_rounded, color: activeColor.withOpacity(0.7), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassInputCard({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    TextInputType keyboardType = TextInputType.number,
    bool isNumeric = true,
    String? hintText,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: activeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: activeColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 2),
                    TextFormField(
                      controller: controller,
                      keyboardType: keyboardType,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      cursorColor: activeColor,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: hintText,
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: Colors.white38,
                        ),
                        errorStyle: const TextStyle(height: 0.1, fontSize: 0),
                      ),
                      validator: isNumeric
                          ? (value) {
                              if (value == null || value.isEmpty) return "";
                              final numValue = num.tryParse(value);
                              if (numValue == null || numValue < 0) return "";
                              return null;
                            }
                          : null,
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

  Widget _buildSaveButton(Color activeColor, bool isMaster) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: activeColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _saveSettings,
        style: ElevatedButton.styleFrom(
          backgroundColor: activeColor,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline_rounded, size: 22, color: Colors.black),
            const SizedBox(width: 10),
            Text(
              "Değişiklikleri Kaydet",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
