import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';
import '../providers/crisis_log_provider.dart';
import '../providers/forecasting_provider.dart';
import '../providers/stats_provider.dart';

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

  @override
  Widget build(BuildContext context) {
    final riskScore = ref.watch(riskForecastingNotifierProvider).value?[DateTime.now().hour] ?? 0.0;
    final riskWarning = ref.watch(getRiskWarningProvider(riskScore));
    final statsAsync = ref.watch(quitStatsProvider);
    
    final Color dynamicTimerColor = statsAsync.value != null
        ? SmokeFreeColorEngine.getColorForDuration(statsAsync.value!.duration)
        : const Color(0xFFEF4444); // default red

    final Color targetIntensityColor = dynamicTimerColor;
    final String langCode = ref.watch(localeProvider).languageCode;

    final List<Map<String, String>> triggerOptions = [
      {'key': 'Stres', 'label': DynamicTranslations.get(langCode, 'trigger_stress')},
      {'key': 'Yemek Sonrası', 'label': DynamicTranslations.get(langCode, 'trigger_after_meal')},
      {'key': 'Alkol', 'label': DynamicTranslations.get(langCode, 'trigger_alcohol')},
      {'key': 'Sosyal', 'label': DynamicTranslations.get(langCode, 'trigger_social')},
      {'key': 'Sıkılma', 'label': DynamicTranslations.get(langCode, 'trigger_boredom')},
    ];

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFF0F1115),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            DynamicTranslations.get(langCode, 'urge_log_title'),
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 16,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            tooltip: DynamicTranslations.get(langCode, 'back_tooltip'),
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
                  DynamicTranslations.get(langCode, 'urge_log_question'),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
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
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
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
                                  fontWeight: FontWeight.bold,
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
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    DynamicTranslations.get(langCode, 'urge_log_intensity'),
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: currentColor.withOpacity(0.20),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: currentColor.withOpacity(0.5),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      "$_intensity / 10",
                                      style: GoogleFonts.jetBrainsMono(
                                        color: currentColor,
                                        fontWeight: FontWeight.bold,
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
                                  activeTrackColor: dynamicTimerColor,
                                  inactiveTrackColor: Colors.white24,
                                  thumbColor: dynamicTimerColor,
                                  overlayColor: dynamicTimerColor.withOpacity(0.20),
                                  thumbShape: const RoundSliderThumbShape(),
                                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                                ),
                                child: Slider(
                                  value: _intensity.toDouble(),
                                  min: 1,
                                  max: 10,
                                  divisions: 9,
                                  activeColor: dynamicTimerColor,
                                  inactiveColor: Colors.white24,
                                  thumbColor: dynamicTimerColor,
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
                  DynamicTranslations.get(langCode, 'urge_log_trigger'),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: triggerOptions.map((Map<String, String> item) {
                    final String key = item['key']!;
                    final String label = item['label']!;
                    final bool isSelected = _selectedTrigger == key;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedTrigger = isSelected ? null : key);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? dynamicTimerColor.withOpacity(0.25)
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? dynamicTimerColor
                                : Colors.white.withOpacity(0.1),
                            width: isSelected ? 1.2 : 1.0,
                          ),
                        ),
                        child: Text(
                          label,
                          style: GoogleFonts.plusJakartaSans(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
                  DynamicTranslations.get(langCode, 'urge_log_notes'),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _noteController,
                  maxLines: 4,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: DynamicTranslations.get(langCode, 'urge_log_hint'),
                    hintStyle: GoogleFonts.plusJakartaSans(
                      color: Colors.white38,
                      fontSize: 12,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: dynamicTimerColor,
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
                            Color.lerp(dynamicTimerColor, Colors.black, 0.35)!,
                            dynamicTimerColor,
                          ],
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: dynamicTimerColor.withOpacity(0.35),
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
                                  DynamicTranslations.get(langCode, 'urge_log_save_btn'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.bold,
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
        backgroundColor: Colors.redAccent.withOpacity(0.95),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}
