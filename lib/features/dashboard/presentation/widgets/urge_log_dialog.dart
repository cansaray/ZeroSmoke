import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../providers/crisis_log_provider.dart';
import '../providers/forecasting_provider.dart';

/// Full screen page for logging crisis / urge events
class UrgeLogDialog extends ConsumerStatefulWidget {
  const UrgeLogDialog({super.key});

  @override
  ConsumerState<UrgeLogDialog> createState() => _UrgeLogDialogState();
}

class _UrgeLogDialogState extends ConsumerState<UrgeLogDialog> {
  int _intensity = 5;
  String? _selectedTrigger;
  final String _selectedSleep = "Good";
  final TextEditingController _noteController = TextEditingController();

  final List<String> _triggers = <String>["Stres", "Yemek Sonrası", "Alkol", "Sosyal", "Sıkılma"];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// Calculates dynamic color scale based on desire intensity (1-10)
  Color _getIntensityColor(int intensity, DayCycleTheme theme) {
    if (intensity <= 3) {
      // 1 - 3 (Low Request): Refreshing mint green / turquoise (#10B981)
      return const Color(0xFF10B981);
    } else if (intensity <= 7) {
      // 4 - 7 (Medium Request): Amber / warm orange (#F59E0B)
      return const Color(0xFFF59E0B);
    } else {
      // 8 - 10 (Critical Request): Vibrant emergency red (#EF4444)
      return const Color(0xFFEF4444);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final riskScore = ref.watch(riskForecastingNotifierProvider).value?[DateTime.now().hour] ?? 0.0;
    final riskWarning = ref.watch(getRiskWarningProvider(riskScore));
    final Color targetIntensityColor = _getIntensityColor(_intensity, dayCycleTheme);

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          Navigator.of(context).pop();
        }
      },
      child: Container(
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
        child: Container(
          color: Colors.black.withValues(alpha: 0.30),
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: Colors.transparent,
            appBar: CustomAppBar(
              title: "KRİZ GÜNLÜĞÜ",
              titleStyle: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFEF4444),
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                fontSize: 16,
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                tooltip: "Geri Dön",
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop();
                },
              ),
            ),
            body: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "Şu an ne hissediyorsun?",
                      style: GoogleFonts.plusJakartaSans(
                        color: dayCycleTheme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (riskScore > 0) ...<Widget>[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: dayCycleTheme.ambientColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: Color(0xFFEF4444),
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    riskWarning,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFEF4444),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),

                    // Smart Desire Intensity Slider Card
                    TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: targetIntensityColor),
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      builder: (BuildContext context, Color? animatedColor, Widget? child) {
                        final Color currentColor = animatedColor ?? targetIntensityColor;
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: dayCycleTheme.ambientColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  width: 0.8,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        "İSTEK ŞİDDETİ",
                                        style: GoogleFonts.plusJakartaSans(
                                          color: dayCycleTheme.textSecondary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: currentColor.withValues(alpha: 0.20),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: currentColor.withValues(alpha: 0.5),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Text(
                                          "$_intensity / 10",
                                          style: GoogleFonts.jetBrainsMono(
                                            color: currentColor,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 6,
                                      activeTrackColor: currentColor,
                                      inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
                                      thumbColor: currentColor,
                                      overlayColor: currentColor.withValues(alpha: 0.20),
                                      thumbShape: const RoundSliderThumbShape(),
                                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                                    ),
                                    child: Slider(
                                      value: _intensity.toDouble(),
                                      min: 1,
                                      max: 10,
                                      divisions: 9,
                                      activeColor: currentColor,
                                      inactiveColor: Colors.white.withValues(alpha: 0.15),
                                      thumbColor: currentColor,
                                      onChanged: (double val) {
                                        HapticFeedback.lightImpact();
                                        setState(() => _intensity = val.toInt());
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Trigger Chips
                    Text(
                      "TETİKLEYİCİ",
                      style: GoogleFonts.plusJakartaSans(
                        color: dayCycleTheme.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _triggers.map((String t) {
                        final bool isSelected = _selectedTrigger == t;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedTrigger = isSelected ? null : t);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? dayCycleTheme.accentColor.withValues(alpha: 0.25)
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? dayCycleTheme.accentColor
                                    : Colors.white.withValues(alpha: 0.08),
                                width: isSelected ? 1.2 : 0.8,
                              ),
                            ),
                            child: Text(
                              t,
                              style: GoogleFonts.plusJakartaSans(
                                color: isSelected ? dayCycleTheme.textPrimary : dayCycleTheme.textSecondary,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 28),

                    // Notes Input
                    Text(
                      "NOTLARINIZ",
                      style: GoogleFonts.plusJakartaSans(
                        color: dayCycleTheme.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _noteController,
                      maxLines: 4,
                      style: GoogleFonts.plusJakartaSans(
                        color: dayCycleTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: "Düşüncelerini buraya yaz... (Örn: Çok stresliyim)",
                        hintStyle: GoogleFonts.plusJakartaSans(
                          color: dayCycleTheme.textSecondary,
                          fontSize: 12,
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.04),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(
                            color: dayCycleTheme.accentColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Action Button with SafeArea Protection
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              colors: <Color>[
                                const Color(0xFFEF4444),
                                dayCycleTheme.accentColor,
                              ],
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: const Color(0xFFEF4444).withValues(alpha: 0.30),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () async {
                                HapticFeedback.heavyImpact();
                                final String notes = _noteController.text;

                                await ref.read(crisisLogNotifierProvider.notifier).logUrge(
                                  intensity: _intensity,
                                  trigger: _selectedTrigger,
                                  notes: notes,
                                  sleepQuality: _selectedSleep,
                                );

                                if (!context.mounted) return;
                                Navigator.pop(context);

                                _showRecommendation(context, notes);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    const Icon(Icons.add_task_rounded, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Text(
                                      "GÜNLÜĞE EKLE",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                        fontSize: 15,
                                        color: Colors.white,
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showRecommendation(BuildContext context, String notes) {
    String sentiment = "Neutral";
    if (notes.toLowerCase().contains("stres") || notes.toLowerCase().contains("kızgın")) sentiment = "Öfkeli";
    if (notes.toLowerCase().contains("üzgün") || notes.toLowerCase().contains("yalnız")) sentiment = "Hüzünlü";

    final String recommendation = ref.read(getCrisisToolkitRecommendationProvider(sentiment));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            const Icon(Icons.auto_awesome, color: Colors.amberAccent),
            const SizedBox(width: 12),
            Expanded(child: Text(recommendation, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12))),
          ],
        ),
        backgroundColor: Colors.redAccent.withValues(alpha: 0.95),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}
