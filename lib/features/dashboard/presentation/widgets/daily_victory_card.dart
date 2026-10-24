import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/marquee_text.dart';

/// Dynamic Daily Victory & Motivation Card for Dashboard
class DailyVictoryCard extends ConsumerWidget {
  final QuitStats metrics;
  final Color primaryColor;
  final VoidCallback? onTapShare;

  const DailyVictoryCard({
    super.key,
    required this.metrics,
    required this.primaryColor,
    this.onTapShare,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int cleanDays = metrics.duration.inDays;
    final int notSmoked = metrics.notSmokedCount;
    final String savedFormatted = CurrencyFormatter.format(metrics.savedMoney);

    String message;
    IconData cardIcon;
    if (cleanDays == 0) {
      message = "İlk günün harika başlangıcı! $notSmoked sigara pas geçildi. Her geçen saat ciğerlerin yenileniyor.";
      cardIcon = Icons.bolt_rounded;
    } else if (cleanDays < 7) {
      message = "$cleanDays gündür kararlısın! $savedFormatted cebinde kaldı. Vücudun nikotinden arınıyor.";
      cardIcon = Icons.military_tech_rounded;
    } else if (cleanDays < 30) {
      message = "$cleanDays günlük harika seri! $notSmoked sigarayı içmedin. Akciğer kapasiten hızla yükseliyor.";
      cardIcon = Icons.diamond_rounded;
    } else {
      message = "$cleanDays günlük muazzam zafer! $savedFormatted tasarruf sağladın. Sağlık hedeflerine adım adım ulaşıyorsun.";
      cardIcon = Icons.workspace_premium_rounded;
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (onTapShare != null) {
          onTapShare!();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              primaryColor.withOpacity(0.18),
              const Color(0xFF00E5FF).withOpacity(0.08),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: primaryColor.withOpacity(0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.10),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.withOpacity(0.20),
              ),
              child: Icon(
                cardIcon,
                color: primaryColor,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MarqueeText(
                text: message,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withOpacity(0.95),
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.share_rounded,
              color: primaryColor.withOpacity(0.85),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
