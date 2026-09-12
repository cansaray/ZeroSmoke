import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../providers/stats_provider.dart';

class AvoidedDetailScreen extends ConsumerWidget {
  const AvoidedDetailScreen({super.key});

  static Future<void> navigateTo(BuildContext context) {
    HapticFeedback.mediumImpact();
    return Navigator.pushNamed(context, AppRouter.avoidedDetail);
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final int notSmokedCount = stats?.notSmokedCount ?? 0;
    final double dailyCigarettes = (stats?.cigarettesPerDay ?? 20).toDouble();

    const Color accentCyan = Color(0xFF00E5FF);
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    final int weeklyTarget = (dailyCigarettes * 7).toInt();
    final int monthlyTarget = (dailyCigarettes * 30).toInt();
    final int yearlyTarget = (dailyCigarettes * 365).toInt();

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: "İÇİLMEYEN SİGARA DETAYI",
          titleStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            tooltip: "Geri Dön",
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20, 16, 20, 40 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppThemeTokens.darkSlate,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: accentCyan.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    gradient: LinearGradient(
                      colors: <Color>[
                        accentCyan.withValues(alpha: 0.15),
                        accentCyan.withValues(alpha: 0.02),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentCyan.withValues(alpha: 0.18),
                        ),
                        child: const Icon(
                          Icons.smoke_free_rounded,
                          color: accentCyan,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "TOPLAM İÇİLMEYEN SİGARA",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accentCyan,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Hero(
                          tag: 'hero-avoided-metric-value',
                          flightShuttleBuilder: metricFlightShuttleBuilder,
                          child: Material(
                            color: Colors.transparent,
                            child: Text(
                              "${_formatNumber(notSmokedCount)} ADET",
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  "SAĞLIK & KAZANÇ DENGESİ",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppThemeTokens.metallicGold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),

                _CollapsibleDetailCard(
                  title: "Engellenen Katran",
                  value: "${(notSmokedCount * 0.01).toStringAsFixed(1)} gram",
                  subtitle: "Akciğerlerinize çekilmeyen zararlı katran birikimi",
                  icon: Icons.shield_rounded,
                  color: const Color(0xFF10B981),
                ),
                const SizedBox(height: 10),
                _CollapsibleDetailCard(
                  title: "Engellenen Nikotin",
                  value: "${(notSmokedCount * 1.2).toStringAsFixed(0)} mg",
                  subtitle: "Kanda emilmesi engellenen toksik nikotin miktarı",
                  icon: Icons.favorite_rounded,
                  color: accentCyan,
                ),
                const SizedBox(height: 10),
                _CollapsibleDetailCard(
                  title: "Önlenen Paketteki Sigaralar",
                  value: "${(notSmokedCount / 20).toStringAsFixed(1)} paket",
                  subtitle: "Satın alınmayarak engellenen toplam paket sayısı",
                  icon: Icons.inventory_2_rounded,
                  color: AppThemeTokens.metallicGold,
                ),
                const SizedBox(height: 20),

                Text(
                  "HEDEFLENEN PROJEKSİYON",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppThemeTokens.metallicGold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),

                _buildProjectionCard(
                  title: "1 Haftada Engellenecek",
                  count: weeklyTarget,
                  isAchieved: notSmokedCount >= weeklyTarget && notSmokedCount > 0,
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "1 Ayda Engellenecek",
                  count: monthlyTarget,
                  isAchieved: notSmokedCount >= monthlyTarget && notSmokedCount > 0,
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "1 Yılda Engellenecek",
                  count: yearlyTarget,
                  isAchieved: notSmokedCount >= yearlyTarget && notSmokedCount > 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectionCard({
    required String title,
    required int count,
    required bool isAchieved,
  }) {
    const Color cyanColor = Color(0xFF00E5FF);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeTokens.darkSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAchieved
              ? cyanColor.withValues(alpha: 0.45)
              : AppThemeTokens.borderSubtleWhite,
          width: isAchieved ? 1.2 : 0.8,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
                if (isAchieved)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: cyanColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: cyanColor.withValues(alpha: 0.4),
                        width: 0.6,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.check_circle_rounded,
                          color: cyanColor,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          "KAZANILDI",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: cyanColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              "${_formatNumber(count)} Adet",
              style: GoogleFonts.jetBrainsMono(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isAchieved ? cyanColor : Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapsibleDetailCard extends StatefulWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _CollapsibleDetailCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  State<_CollapsibleDetailCard> createState() => _CollapsibleDetailCardState();
}

class _CollapsibleDetailCardState extends State<_CollapsibleDetailCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppThemeTokens.darkSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppThemeTokens.borderSubtleWhite, width: 0.8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.color.withValues(alpha: 0.15),
                      ),
                      child: Icon(widget.icon, color: widget.color, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox(width: double.infinity, height: 0),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                widget.subtitle,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: Colors.white70,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: widget.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: widget.color.withValues(alpha: 0.35),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                widget.value,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: widget.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 250),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
