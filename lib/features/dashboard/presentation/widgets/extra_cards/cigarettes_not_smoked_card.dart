import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/theme/day_cycle_theme.dart';
import '../../../../../core/theme/day_cycle_controller.dart';
import '../../providers/stats_provider.dart';
import '../../screens/avoided_detail_screen.dart';

String formatTurkishNumber(int number) {
  return number.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
}

class CigarettesNotSmokedCard extends ConsumerWidget {
  final bool isCompact;

  const CigarettesNotSmokedCard({
    super.key,
    this.isCompact = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final int notSmokedCount = stats?.notSmokedCount ?? 0;

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final Color textColor = dayCycleTheme.textPrimary;
    const Color accentCyan = Color(0xFF00E5FF);

    return InkWell(
      onTap: () => AvoidedDetailScreen.navigateTo(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: EdgeInsets.all(isCompact ? 10 : 14),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: EdgeInsets.all(isCompact ? 8 : 10),
              decoration: BoxDecoration(
                color: accentCyan.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: accentCyan.withValues(alpha: 0.30),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                Icons.smoke_free_rounded,
                color: accentCyan,
                size: isCompact ? 18 : 22,
              ),
            ),
            SizedBox(width: isCompact ? 10 : 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "İÇİLMEYEN SİGARA",
                      maxLines: 1,
                      softWrap: false,
                      style: GoogleFonts.plusJakartaSans(
                        color: accentCyan,
                        fontWeight: FontWeight.w800,
                        fontSize: 9,
                        letterSpacing: 1.0,
                        shadows: <Shadow>[
                          Shadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Hero(
                      tag: 'hero-avoided-metric-value',
                      flightShuttleBuilder: metricFlightShuttleBuilder,
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          "${formatTurkishNumber(notSmokedCount)} Adet",
                          maxLines: 1,
                          softWrap: false,
                          style: GoogleFonts.plusJakartaSans(
                            color: textColor,
                            fontSize: isCompact ? 15 : 18,
                            fontWeight: FontWeight.w900,
                            shadows: <Shadow>[
                              Shadow(
                                color: Colors.black.withOpacity(0.7),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
