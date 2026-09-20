import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/utils/currency_formatter.dart';
import '../../providers/stats_provider.dart';
import '../../screens/savings_detail_screen.dart';
import '../interactive_3d_flip_glass_card.dart';

/// Reusable 3D Flip Glassmorphism card for "Money Saved" (Tasarruf) metric.
class FinancialSavingsCard extends ConsumerWidget {
  final double height;

  const FinancialSavingsCard({
    super.key,
    this.height = 115.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final QuitStats? metrics = ref.watch(quitStatsProvider).value;
    final double savedMoney = metrics?.savedMoney ?? 0.0;

    return Interactive3DFlipGlassCard(
      title: "TASARRUF",
      value: CurrencyFormatter.format(savedMoney),
      icon: Icons.account_balance_wallet,
      accentColor: Colors.greenAccent,
      height: height,
      onLongPress: () => SavingsDetailScreen.navigateTo(context),
      backWidget: _buildSavingsBackWidget(context, metrics),
    );
  }

  Widget _buildSavingsBackWidget(BuildContext context, QuitStats? metrics) {
    final double packPrice =
        (metrics != null && metrics.pricePerPack > 0) ? metrics.pricePerPack : 130.0;
    final int packCigs =
        (metrics != null && metrics.cigarettesPerPack > 0) ? metrics.cigarettesPerPack : 20;
    final int perDay =
        (metrics != null && metrics.cigarettesPerDay > 0) ? metrics.cigarettesPerDay : 20;
    final double dailyCost = (perDay / packCigs) * packPrice;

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
                  "GELECEK TASARRUF PROJEKSİYONU",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.greenAccent,
                    fontSize: 9,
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
                  "Aylık:",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 10, color: Colors.white70),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CurrencyFormatter.format(dailyCost * 30.0),
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.greenAccent),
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
                  "Yıllık:",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 10, color: Colors.white70),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CurrencyFormatter.format(dailyCost * 365.0),
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyanAccent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
