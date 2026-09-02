import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/crisis_log_provider.dart';
import '../providers/forecasting_provider.dart';

/// A glassmorphic modal bottom sheet for logging crisis / urge events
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

  final List<String> _triggers = ["Stres", "Yemek Sonrası", "Alkol", "Sosyal", "Sıkılma"];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final riskScore = ref.watch(riskForecastingNotifierProvider).value?[DateTime.now().hour] ?? 0.0;
    final riskWarning = ref.watch(getRiskWarningProvider(riskScore));

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.25),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
            border: Border.all(
              color: Colors.white.withOpacity(0.20),
              width: 0.8,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "KRİZ GÜNLÜĞÜ",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Şu an ne hissediyorsun?",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (riskScore > 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (riskScore > 7 ? Colors.redAccent : Colors.amberAccent).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: (riskScore > 7 ? Colors.redAccent : Colors.amberAccent).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          riskScore > 7 ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                          color: riskScore > 7 ? Colors.redAccent : Colors.amberAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            riskWarning,
                            style: GoogleFonts.plusJakartaSans(
                              color: riskScore > 7 ? Colors.redAccent : Colors.amberAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                
                // Intensity Slider
                Text(
                  "İSTEK ŞİDDETİ: $_intensity",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Slider(
                  value: _intensity.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: Colors.redAccent,
                  inactiveColor: Colors.white.withOpacity(0.20),
                  thumbColor: Colors.redAccent,
                  onChanged: (val) {
                    HapticFeedback.lightImpact();
                    setState(() => _intensity = val.toInt());
                  },
                ),
                
                const SizedBox(height: 24),
                
                // Triggers
                Text(
                  "TETİKLEYİCİ",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _triggers.map((t) {
                    final isSelected = _selectedTrigger == t;
                    return ChoiceChip(
                      label: Text(t),
                      selected: isSelected,
                      onSelected: (val) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedTrigger = val ? t : null);
                      },
                      backgroundColor: Colors.white.withOpacity(0.08),
                      selectedColor: Colors.redAccent.withOpacity(0.25),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.white.withOpacity(0.70),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: isSelected ? Colors.redAccent.withOpacity(0.6) : Colors.white.withOpacity(0.12),
                      ),
                    );
                  }).toList(),
                ),
                
                const SizedBox(height: 32),
                
                // Notes Input
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: "Düşüncelerini buraya yaz... (Örn: Çok stresliyim)",
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.40)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Action Button
                ElevatedButton(
                  onPressed: () async {
                    HapticFeedback.heavyImpact();
                    final notes = _noteController.text;
                    
                    await ref.read(crisisLogNotifierProvider.notifier).logUrge(
                      intensity: _intensity,
                      trigger: _selectedTrigger,
                      notes: notes,
                      sleepQuality: _selectedSleep,
                    );
                    
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    
                    // Show recommendation
                    _showRecommendation(context, notes);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 0,
                  ),
                  child: Text(
                    "GÜNLÜĞE EKLE",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      fontSize: 15,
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
    
    final recommendation = ref.read(getCrisisToolkitRecommendationProvider(sentiment));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Colors.amberAccent),
            const SizedBox(width: 12),
            Expanded(child: Text(recommendation, style: const TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
        backgroundColor: Colors.redAccent.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}
