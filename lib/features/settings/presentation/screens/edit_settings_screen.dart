import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:confetti/confetti.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';
import 'dart:ui';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/theme/custom_decorations.dart';
import '../../../../core/theme/theme_provider.dart' as core_theme;
import '../../../../core/performance/performance_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:local_auth/local_auth.dart';

class EditSettingsScreen extends ConsumerStatefulWidget {
  const EditSettingsScreen({super.key});

  @override
  ConsumerState<EditSettingsScreen> createState() => _EditSettingsScreenState();
}

class _EditSettingsScreenState extends ConsumerState<EditSettingsScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late ConfettiController _confettiController;
  late AnimationController _particleController;
  late AnimationController _glowController;
  late AnimationController _reflectionController;
  late AnimationController _borderPulseController;
  late AudioPlayer _audioPlayer;
  final LocalAuthentication _auth = LocalAuthentication();
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  double _gyroX = 0, _gyroY = 0;
  double _implicitTiltX = 0, _implicitTiltY = 0;
  late DateTime _selectedDate;
  late TextEditingController _dailyCountController;
  late TextEditingController _packSizeController;
  late TextEditingController _packPriceController;
  late TextEditingController _timePerCigaretteController;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _reflectionController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _borderPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    _gyroscopeSubscription = gyroscopeEvents.listen((GyroscopeEvent event) {
      if (mounted) {
        setState(() {
          _gyroX = (_gyroX + event.y * 2).clamp(-20, 20);
          _gyroY = (_gyroY + event.x * 2).clamp(-20, 20);
        });
      }
    });

    final DashboardState currentState = ref.read(dashboardNotifierProvider);
    _selectedDate = currentState.quitDate;
    _dailyCountController = TextEditingController(text: currentState.dailyCigaretteCount.toString());
    _packSizeController = TextEditingController(text: currentState.cigarettesPerPack.toString());
    _packPriceController = TextEditingController(text: currentState.packPrice.toString());
    _timePerCigaretteController = TextEditingController(text: currentState.minutesPerCigarette.toString());
    
    _dailyCountController.addListener(() => setState(() {}));
    _packSizeController.addListener(() => setState(() {}));
    _packPriceController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _particleController.dispose();
    _glowController.dispose();
    _reflectionController.dispose();
    _borderPulseController.dispose();
    _audioPlayer.dispose();
    _gyroscopeSubscription?.cancel();
    _dailyCountController.dispose();
    _packSizeController.dispose();
    _packPriceController.dispose();
    _timePerCigaretteController.dispose();
    super.dispose();
  }

  double get _calculateDailySavings {
    final daily = double.tryParse(_dailyCountController.text) ?? 0;
    final size = double.tryParse(_packSizeController.text) ?? 1;
    final price = double.tryParse(_packPriceController.text) ?? 0;
    if (size == 0) return 0;
    return (daily / size) * price;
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
      firstDate: DateTime(2020),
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
        colorScheme: ColorScheme.light(
          primary: Colors.green.shade700,
          onSurface: Colors.black87,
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
    
    // 1. Biometric Confirmation (Critical change check)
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
    final int packSize = int.tryParse(_dailyCountController.text) ?? 20;
    final double packPrice = double.tryParse(_packPriceController.text) ?? 130.0;
    final int timePerCigarette = int.tryParse(_timePerCigaretteController.text) ?? 5;

    final DashboardState updatedState = currentState.copyWith(
      quitDate: _selectedDate,
      dailyCigaretteCount: dailyCount,
      cigarettesPerPack: packSize,
      packPrice: packPrice,
      minutesPerCigarette: timePerCigarette,
    );

    ref.read(dashboardNotifierProvider.notifier).updateState(updatedState);
    
    _confettiController.play();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Başarıyla Güncellendi! 🎉 Aylık kazancın: ${(_calculateDailySavings * 30).toStringAsFixed(0)} TL"),
          backgroundColor: Colors.green.shade800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
    final Color activeColor = isMaster ? const Color(0xFFFFD700) : const Color(0xFF00E5FF); // Premium Cyan
    final theme = Theme.of(context);
    final perfState = ref.watch(performanceProvider);

    return Scaffold(
      backgroundColor: Colors.black, // General app style
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(title: "Bırakma Bilgilerim"),
      body: Stack(
        children: [
          // 3. Genel Background Stili Uygulama
          _buildGlobalBackground(isMaster, theme),

          // Dynamic Background Elements
          if (!perfState.isLiteMode) _buildDynamicBackground(isMaster, activeColor),
          
          // Particle System
          if (!perfState.isLiteMode) _buildParticleSystem(activeColor),
          
          // Global Blur
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 10 * perfState.blurFactor, 
                sigmaY: 10 * perfState.blurFactor,
              ),
              child: Container(color: Colors.transparent),
            ),
          ),
          
          SafeArea(
            child: AnimationLimiter(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: AnimationConfiguration.toStaggeredList(
                      duration: const Duration(milliseconds: 500),
                      childAnimationBuilder: (widget) => FadeInAnimation(
                        child: SlideAnimation(verticalOffset: 30, child: widget),
                      ),
                      children: <Widget>[
                        _buildHeader(isMaster, activeColor),
                        const SizedBox(height: 30),
                        _buildTiltWrapper(_buildDatePickerCard(isMaster, activeColor)),
                        const SizedBox(height: 16),
                        _buildTiltWrapper(_buildInputCard("Günde içilen sigara sayısı", _dailyCountController, Icons.smoke_free_rounded, isMaster, activeColor)),
                        const SizedBox(height: 16),
                        _buildTiltWrapper(_buildInputCard("Paketteki sigara sayısı", _packSizeController, Icons.inventory_2_rounded, isMaster, activeColor)),
                        const SizedBox(height: 16),
                        _buildTiltWrapper(_buildInputCard("Paketin fiyatı (TL)", _packPriceController, Icons.account_balance_wallet_rounded, isMaster, activeColor)),
                        const SizedBox(height: 16),
                        _buildTiltWrapper(_buildInputCard("Bir sigara içme süresi (dk)", _timePerCigaretteController, Icons.timer_rounded, isMaster, activeColor)),
                        
                        const SizedBox(height: 24),
                        _buildTiltWrapper(_buildSavingsPreview(isMaster, activeColor)),
                        
                        const SizedBox(height: 24),
                        _buildPredictiveHealthMilestones(isMaster, activeColor),
                        
                        const SizedBox(height: 40),
                        _buildSaveButton(activeColor, isMaster),
                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ),
              ),
            ),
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

  Widget _buildGlobalBackground(bool isMaster, ThemeData theme) {
    final currentTheme = ref.watch(core_theme.themeProvider).currentTheme;
    return Stack(
      children: [
        Positioned.fill(
          child: currentTheme.backgroundImageUrl != null
              ? Image.network(
                  currentTheme.backgroundImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(color: Colors.black),
                )
              : Container(color: Colors.black),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withOpacity(0.4),
                  Colors.transparent,
                  isMaster ? const Color(0xFF1A1A0D).withOpacity(0.8) : Colors.black.withOpacity(0.9),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTiltWrapper(Widget child) {
    return Listener(
      onPointerDown: (event) {
        setState(() {
          _implicitTiltX = (event.localPosition.dy / 100).clamp(-0.5, 0.5);
          _implicitTiltY = (event.localPosition.dx / 100).clamp(-0.5, 0.5);
        });
      },
      onPointerUp: (event) {
        setState(() {
          _implicitTiltX = 0;
          _implicitTiltY = 0;
        });
      },
      child: TweenAnimationBuilder(
        duration: const Duration(milliseconds: 200),
        tween: Tween<double>(begin: 0, end: 1),
        builder: (context, value, _) {
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX((_gyroY * 0.01) + (_implicitTiltX * 0.1))
              ..rotateY((_gyroX * 0.01) - (_implicitTiltY * 0.1)),
            alignment: Alignment.center,
            child: child,
          );
        },
      ),
    );
  }

  Widget _buildGlassEffect({required Widget child, required double opacity, required Color activeColor}) {
    final perfState = ref.watch(performanceProvider);
    return AnimatedBuilder(
      animation: _borderPulseController,
      builder: (context, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 15 * perfState.blurFactor, 
              sigmaY: 15 * perfState.blurFactor,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: activeColor.withOpacity(perfState.isLiteMode ? opacity * 2 : opacity),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Color.lerp(
                    activeColor.withOpacity(opacity * 2),
                    activeColor.withOpacity(0.6),
                    perfState.isLiteMode ? 0 : _borderPulseController.value,
                  )!,
                  width: 1.5,
                ),
              ),
              child: Stack(
                children: [
                  child,
                  if (!perfState.isLiteMode) _buildReflectionStreak(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReflectionStreak() {
    return AnimatedBuilder(
      animation: _reflectionController,
      builder: (context, child) {
        return Positioned.fill(
          child: FractionallySizedBox(
            widthFactor: 0.5,
            alignment: Alignment(-2.0 + (_reflectionController.value * 4.0), 0.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.0),
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.0),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticleSystem(Color activeColor) {
    final perfState = ref.watch(performanceProvider);
    final bool isLowPower = MediaQuery.of(context).platformBrightness == Brightness.dark;
    final int particleCount = (isLowPower ? 12 : 25) * perfState.particleMultiplier;

    if (particleCount == 0) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: SettingsBackgroundParticlePainter(
            progress: _particleController.value,
            color: activeColor.withOpacity(0.1),
            count: particleCount,
          ),
        );
      },
    );
  }

  Widget _buildPredictiveHealthMilestones(bool isMaster, Color activeColor) {
    final now = DateTime.now();
    final difference = now.difference(_selectedDate);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            "SAĞLIK ÖNGÖRÜLERİ",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _healthBadge("Nabız Düzenlenmesi", "20 Dakika", Icons.favorite_rounded, difference.inMinutes >= 20, activeColor, isMaster),
              _healthBadge("Oksijen Seviyesi", "12 Saat", Icons.air_rounded, difference.inHours >= 12, activeColor, isMaster),
              _healthBadge("Sinir Onarımı", "48 Saat", Icons.psychology_rounded, difference.inHours >= 48, activeColor, isMaster),
              _healthBadge("Kalp Riski Yarısı", "1 Yıl", Icons.health_and_safety_rounded, difference.inDays >= 365, activeColor, isMaster),
            ],
          ),
        ),
      ],
    );
  }

  Widget _healthBadge(String title, String time, IconData icon, bool isReached, Color activeColor, bool isMaster) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.only(right: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isReached 
                      ? activeColor.withOpacity(0.15) 
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isReached 
                        ? activeColor.withOpacity(0.3 + (_glowController.value * 0.2)) 
                        : Colors.white.withOpacity(0.1),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: isReached ? activeColor : Colors.white24),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isReached ? Colors.white : Colors.white38,
                          ),
                        ),
                        Text(
                          time,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isReached ? activeColor.withOpacity(0.8) : Colors.white24,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDynamicBackground(bool isMaster, Color activeColor) {
    return Stack(
      children: [
        AnimatedPositioned(
          duration: const Duration(milliseconds: 100),
          top: 100 + _gyroY,
          left: 50 + _gyroX,
          child: _blurredCircle(activeColor.withOpacity(0.12), 300),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 100),
          bottom: 100 - _gyroY,
          right: -50 - _gyroX,
          child: _blurredCircle(activeColor.withOpacity(0.08), 400),
        ),
      ],
    );
  }

  Widget _blurredCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 80,
            spreadRadius: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsPreview(bool isMaster, Color activeColor) {
    final daily = _calculateDailySavings;
    final monthly = daily * 30;

    return _buildGlassEffect(
      opacity: 0.12,
      activeColor: activeColor,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _previewItem("GÜNLÜK TASARRUF", "${daily.toStringAsFixed(1)} TL", activeColor, isMaster),
                Container(width: 1, height: 40, color: activeColor.withOpacity(0.2)),
                _previewItem("AYLIK TASARRUF", "${monthly.toStringAsFixed(0)} TL", activeColor, isMaster),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 80,
              child: _buildSavingsChart(activeColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsChart(Color activeColor) {
    final daily = _calculateDailySavings;
    if (daily == 0) return const SizedBox();

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(12, (i) => FlSpot(i.toDouble(), daily * 30 * (i + 1))),
            isCurved: true,
            color: activeColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: activeColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewItem(String label, String value, Color activeColor, bool isMaster) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: Colors.white60,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: activeColor,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isMaster, Color activeColor) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: activeColor.withOpacity(0.1),
            boxShadow: CustomDecorations.eliteGlow(activeColor, opacity: 0.1),
          ),
          child: Icon(Icons.settings_suggest_rounded, size: 42, color: activeColor),
        ),
        const SizedBox(height: 16),
        Text(
          "Yolculuğunu Güncelle",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Daha doğru istatistikler için bilgileri güncel tut.",
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerCard(bool isMaster, Color activeColor) {
    return GestureDetector(
      onTap: _pickDateTime,
      child: _buildGlassEffect(
        opacity: 0.1,
        activeColor: activeColor,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: activeColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.calendar_today_rounded, color: activeColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "SİGARA BIRAKMA ZAMANI",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR').format(_selectedDate),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_calendar_rounded, color: activeColor.withOpacity(0.5), size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(String label, TextEditingController controller, IconData icon, bool isMaster, Color activeColor) {
    return _buildGlassEffect(
      opacity: 0.08,
      activeColor: activeColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: activeColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: activeColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  TextFormField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    cursorColor: activeColor,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                      border: InputBorder.none,
                      errorStyle: TextStyle(height: 0.1, fontSize: 0),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return "";
                      final numValue = num.tryParse(value);
                      if (numValue == null || numValue < 0) return "";
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(Color activeColor, bool isMaster) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: CustomDecorations.eliteGlow(activeColor, opacity: 0.3, blurRadius: 25),
      ),
      child: ElevatedButton(
        onPressed: _saveSettings,
        style: ElevatedButton.styleFrom(
          backgroundColor: activeColor,
          foregroundColor: isMaster ? Colors.black : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline_rounded, size: 24),
            const SizedBox(width: 12),
            Text(
              "Değişiklikleri Kaydet",
              style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsBackgroundParticlePainter extends CustomPainter {
  final double progress;
  final Color color;
  final int count;
  final List<Offset> offsets;

  SettingsBackgroundParticlePainter({required this.progress, required this.color, this.count = 20})
      : offsets = List.generate(count, (i) {
          final x = (i * 0.23) % 1.0;
          final y = (i * 0.37) % 1.0;
          return Offset(x, y);
        });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    
    for (var i = 0; i < offsets.length; i++) {
      final offset = offsets[i];
      final x = (offset.dx * size.width + (progress * 50 * (i % 5 + 1))) % size.width;
      final y = (offset.dy * size.height + (progress * 30 * (i % 3 + 1))) % size.height;
      
      canvas.drawCircle(Offset(x, y), (i % 3 + 1).toDouble(), paint);
    }
  }

  @override
  bool shouldRepaint(covariant SettingsBackgroundParticlePainter oldDelegate) => true;
}