import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/marquee_text.dart';
import 'package:zero_smoke/features/dashboard/domain/motivation_service.dart';

/// Dynamic Daily Victory & Motivation Card for Dashboard with Continuous Marquee
class DailyVictoryCard extends StatefulWidget {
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
  State<DailyVictoryCard> createState() => _DailyVictoryCardState();
}

class _DailyVictoryCardState extends State<DailyVictoryCard> {
  late List<MotivationItem> _quotes;

  @override
  void initState() {
    super.initState();
    _quotes = [
      MotivationService.getDailyMotivation(),
      MotivationService.getDailyMotivation(),
    ];
  }

  String _buildStatsMessage(QuitStats metrics) {
    final int cleanDays = metrics.duration.inDays;
    final int notSmoked = metrics.notSmokedCount;
    final String savedFormatted = CurrencyFormatter.format(metrics.savedMoney);

    if (cleanDays == 0) {
      return "İlk günün harika başlangıcı! $notSmoked sigara pas geçildi. Her geçen saat ciğerlerin yenileniyor.";
    } else if (cleanDays < 7) {
      return "$cleanDays gündür kararlısın! $savedFormatted cebinde kaldı. Vücudun nikotinden arınıyor.";
    } else if (cleanDays < 30) {
      return "$cleanDays günlük harika seri! $notSmoked sigarayı içmedin. Akciğer kapasiten hızla yükseliyor.";
    } else {
      return "$cleanDays günlük muazzam zafer! $savedFormatted tasarruf sağladın. Sağlık hedeflerine adım adım ulaşıyorsun.";
    }
  }

  String _buildContinuousText(QuitStats metrics) {
    final String statsMsg = _buildStatsMessage(metrics);
    const String divider = "   ✦   ";
    return "$statsMsg$divider${_quotes[0].content}$divider${_quotes[1].content}$divider";
  }

  @override
  Widget build(BuildContext context) {
    final String fullText = _buildContinuousText(widget.metrics);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (widget.onTapShare != null) {
          widget.onTapShare!();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              widget.primaryColor.withValues(alpha: 0.18),
              const Color(0xFF00E5FF).withValues(alpha: 0.08),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: widget.primaryColor.withValues(alpha: 0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.primaryColor.withValues(alpha: 0.10),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 4),
            Expanded(
              child: MarqueeText(
                text: fullText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.95),
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              Icons.share_rounded,
              color: widget.primaryColor.withValues(alpha: 0.85),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
