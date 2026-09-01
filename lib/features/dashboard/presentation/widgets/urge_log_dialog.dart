import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/crisis_log_provider.dart';

import '../providers/forecasting_provider.dart';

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

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        border: Border.all(color: Colors.red.withValues(alpha: 0.1)),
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
                  color: Colors.white24,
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
                  color: (riskScore > 7 ? Colors.redAccent : Colors.amberAccent).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: (riskScore > 7 ? Colors.redAccent : Colors.amberAccent).withValues(alpha: 0.2)),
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
                color: Colors.white70,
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
              inactiveColor: Colors.white10,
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
                color: Colors.white70,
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
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  selectedColor: Colors.redAccent.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.redAccent : Colors.white60,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: isSelected ? Colors.redAccent.withValues(alpha: 0.5) : Colors.transparent,
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 32),
            
            // Notes
            TextField(
              controller: _noteController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Düşüncelerini buraya yaz... (Örn: Çok stresliyim)",
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.03),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Colors.redAccent),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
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
                minimumSize: const Size(double.infinity, 64),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 0,
              ),
              child: Text(
                "GÜNLÜĞE EKLE",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRecommendation(BuildContext context, String notes) {
    // Basic sentiment logic matches provider for immediate feedback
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
        backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}
