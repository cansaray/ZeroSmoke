import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/utils/currency_formatter.dart';
import '../../providers/stats_provider.dart';
import '../../screens/avoided_detail_screen.dart';
import '../interactive_3d_flip_glass_card.dart';

/// Reusable 3D Flip Glassmorphism card for "Cigarettes Not Smoked" (İçilmeyen Sigara) metric.
class CigarettesNotSmokedCard extends ConsumerWidget {
  final double height;

  const CigarettesNotSmokedCard({
    super.key,
    this.height = 115.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final QuitStats? metrics = ref.watch(quitStatsProvider).value;
    final int notSmokedCount = metrics?.notSmokedCount ?? 0;

    return Interactive3DFlipGlassCard(
      title: "İÇİLMEYEN SİGARA",
      value: CurrencyFormatter.formatInteger(notSmokedCount, suffix: 'Adet'),
      icon: Icons.smoke_free,
      accentColor: Colors.redAccent,
      height: height,
      onLongPress: () => AvoidedDetailScreen.navigateTo(context),
      backWidget: _buildCigarettesBackWidget(context, notSmokedCount),
    );
  }

  Widget _buildCigarettesBackWidget(BuildContext context, int notSmokedCount) {
    final double tarMg = notSmokedCount * 10.0;
    final double timeMins = notSmokedCount * 6.0;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "TOKSİSİTE",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Icon(Icons.flip_camera_android_rounded,
                  size: 14, color: Colors.white38),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "Katran:",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 10, color: Colors.white70),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "~${CurrencyFormatter.formatInteger(tarMg.toInt(), suffix: 'mg')}",
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "Zaman:",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 10, color: Colors.white70),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "~${(timeMins / 60.0).toStringAsFixed(1)} S",
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.lightGreenAccent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
