import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme_tokens.dart';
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

  @override
  Widget build(BuildContext context) {
    final riskScore = ref.watch(riskForecastingNotifierProvider).value?[DateTime.now().hour] ?? 0.0;
    final riskWarning = ref.watch(getRiskWarningProvider(riskScore));
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppThemeTokens.obsidian,
        appBar: CustomAppBar(
          title: "KRİZ GÜNLÜĞÜ",
          titleStyle: GoogleFonts.plusJakartaSans(
            color: Colors.redAccent,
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
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(24, 16, 24, 40 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Şu an ne hissediyorsun?",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (riskScore > 0) ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (riskScore > 7 ? Colors.redAccent : Colors.amberAccent).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: (riskScore > 7 ? Colors.redAccent : Colors.amberAccent).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          riskScore > 7 ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                          color: riskScore > 7 ? Colors.redAccent : Colors.amberAccent,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            riskWarning,
                            style: GoogleFonts.plusJakartaSans(
                              color: riskScore > 7 ? Colors.redAccent : Colors.amberAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 28),

                // Intensity Slider Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppThemeTokens.darkSlate,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppThemeTokens.borderSubtleWhite, width: 0.8),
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
                              color: Colors.white70,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5), width: 0.8),
                            ),
                            child: Text(
                              "$_intensity / 10",
                              style: GoogleFonts.jetBrainsMono(
                                color: Colors.redAccent,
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
                          thumbShape: const RoundSliderThumbShape(),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                        ),
                        child: Slider(
                          value: _intensity.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          activeColor: Colors.redAccent,
                          inactiveColor: Colors.white.withValues(alpha: 0.15),
                          thumbColor: Colors.redAccent,
                          onChanged: (double val) {
                            HapticFeedback.lightImpact();
                            setState(() => _intensity = val.toInt());
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Triggers
                Text(
                  "TETİKLEYİCİ",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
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
                    return ChoiceChip(
                      label: Text(t),
                      selected: isSelected,
                      onSelected: (bool val) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedTrigger = val ? t : null);
                      },
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      selectedColor: Colors.redAccent.withValues(alpha: 0.25),
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 12,
                      ),
                      side: BorderSide(
                        color: isSelected ? Colors.redAccent.withValues(alpha: 0.6) : AppThemeTokens.borderSubtleWhite,
                        width: isSelected ? 1.2 : 0.8,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 28),

                // Notes Input
                Text(
                  "NOTLARINIZ",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _noteController,
                  maxLines: 4,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: "Düşüncelerini buraya yaz... (Örn: Çok stresliyim)",
                    hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white38, fontSize: 12),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppThemeTokens.borderSubtleWhite),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppThemeTokens.borderSubtleWhite),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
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
                    icon: const Icon(Icons.add_task_rounded, color: Colors.white),
                    label: Text(
                      "GÜNLÜĞE EKLE",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 0,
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
        backgroundColor: Colors.redAccent.withValues(alpha: 0.95),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}
