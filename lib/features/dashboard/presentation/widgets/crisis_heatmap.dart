import 'package:flutter/material.dart';
import '../../../../core/localization/dynamic_translations.dart';

class CrisisHeatmap extends StatelessWidget {
  const CrisisHeatmap({super.key});

  @override
  Widget build(BuildContext context) {
    // This would ideally use fl_chart or a custom grid painter
    // For now, I'll build a simple grid to represent the concept
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            "KRİZ YOĞUNLUK HARİTASI",
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          _buildHeatmapGrid(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Text("${DynamicTranslations.get(Localizations.localeOf(context).languageCode, 'low')} ", style: const TextStyle(color: Colors.white38, fontSize: 9)),
              const _LegendBox(color: Colors.white10),
              const _LegendBox(color: Color(0xFFEF4444), opacity: 0.3),
              const _LegendBox(color: Color(0xFFEF4444), opacity: 0.6),
              const _LegendBox(color: Color(0xFFEF4444)),
              const Text(" Yüksek", style: TextStyle(color: Colors.white38, fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapGrid() {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(35, (int index) {
        // Dummy data: some days have crises
        final bool hasCrisis = index % 7 == 0 || index % 5 == 0;
        final double intensity = hasCrisis ? (index % 3 + 1) * 0.3 : 0.0;
        
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: hasCrisis 
                ? const Color(0xFFEF4444).withValues(alpha: intensity.clamp(0.1, 1.0))
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

class _LegendBox extends StatelessWidget {
  final Color color;
  final double opacity;
  const _LegendBox({required this.color, this.opacity = 1.0});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}
