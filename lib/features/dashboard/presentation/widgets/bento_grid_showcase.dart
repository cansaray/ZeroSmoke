import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/analytics_calculation_engine.dart';
import '../providers/willpower_score_provider.dart';
import 'metric_info_dialog.dart';

/// Bento Grid Metric Showcase displaying compact 2x2 frosted glassmorphism cards.
class BentoGridShowcase extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const BentoGridShowcase({
    super.key,
    required this.analyticsData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color accentColor = Color(0xFF38BDF8);
    final WillpowerScoreData willpowerData = ref.watch(willpowerScoreProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Row 1: Card 1 (Past Balance & Opportunity Cost) & Card 2 (Nicotine Load)
        Row(
          children: <Widget>[
            Expanded(
              child: _buildBentoCard(
                context: context,
                accentColor: accentColor,
                iconData: Icons.account_balance_wallet_rounded,
                title: "Geçmiş Bilanço",
                onTap: () {
                  showMetricInfoDialog(
                    context,
                    title: "GEÇMİŞ BİLANÇO & FIRSAT MALİYETİ",
                    badgeText: "Finansal Model",
                    description:
                        "Geçmişte tütüne harcanan düz tutar ile, bu paranın yatırım araçlarında (Altın / Bileşik Getiri) değerlendirilmiş olması durumundaki tahmini bugünkü Fırsat Maliyeti simülasyonudur.",
                    icon: Icons.account_balance_wallet_rounded,
                    accentColor: accentColor,
                    keyTakeaways: [
                      {
                        "label": "Düz Harcama",
                        "value": analyticsData.formattedHistoricalExpenditure
                      },
                      {
                        "label": "Fırsat Maliyeti (Altın/Borsa)",
                        "value": analyticsData.formattedOpportunityCost
                      },
                      {
                        "label": "Bileşik Büyüme",
                        "value": "Yıllık %12 tahmini bileşik getiri oranı baz alınmıştır."
                      },
                    ],
                  );
                },
                valueWidget: Text(
                  analyticsData.formattedHistoricalExpenditure.isEmpty
                      ? "474.500 ₺"
                      : analyticsData.formattedHistoricalExpenditure,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                subBadge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.amber.withOpacity(0.4),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    "Fırsat: ${analyticsData.formattedOpportunityCost}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Colors.amberAccent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBentoCard(
                context: context,
                accentColor: accentColor,
                iconData: Icons.speed_rounded,
                title: "Nikotin Yükü",
                onTap: () {
                  showMetricInfoDialog(
                    context,
                    title: "NİKOTİN YÜKÜ & PAKET-YIL",
                    badgeText: "Tıbbi Ölçüt",
                    description:
                        "Paket-Yıl (Pack-Years), tıpta toplam maruz kalınan tütün toksisitesini belirlemede kullanılan uluslararası biyomedikal standarttır. Günde içilen paket ile yıl sayısının çarpımıdır.",
                    icon: Icons.speed_rounded,
                    accentColor: accentColor,
                    keyTakeaways: [
                      {
                        "label": "Mevcut Yük",
                        "value": "${willpowerData.packYears.toStringAsFixed(1)} Paket/Yıl"
                      },
                      {
                        "label": "Risk Kategorisi",
                        "value": willpowerData.exposureCategory.isNotEmpty
                            ? willpowerData.exposureCategory
                            : "Yüksek Maruziyet"
                      },
                      {
                        "label": "Detoks Süreci",
                        "value": "Sigara bırakıldığında toksisite seviyesi kademeli olarak sıfırlanır."
                      },
                    ],
                  );
                },
                valueWidget: Text(
                  "${willpowerData.packYears.toStringAsFixed(1)} Paket/Yıl",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                subBadge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    willpowerData.exposureCategory.isNotEmpty
                        ? willpowerData.exposureCategory
                        : "Yüksek Maruziyet",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 2: Card 3 (Crave Control) & Card 4 (Willpower Performance)
        Row(
          children: <Widget>[
            Expanded(
              child: _buildBentoCard(
                context: context,
                accentColor: accentColor,
                iconData: Icons.shield_rounded,
                title: "Kriz Kontrolü",
                onTap: () {
                  showMetricInfoDialog(
                    context,
                    title: "KRİZ KONTROLÜ & DİRENÇ",
                    badgeText: "Nörolojik Yeniden Yapılanma",
                    description:
                        "Nikotin krizleri ortalama 3 ile 5 dakika sürer. Başarıyla atlatılan her kriz, beyindeki nikotin reseptörlerinin duyarsızlaşmasını sağlar ve bağımlılık bağlarını kırar.",
                    icon: Icons.shield_rounded,
                    accentColor: accentColor,
                    keyTakeaways: [
                      {
                        "label": "Engellenen Kriz",
                        "value": "${willpowerData.totalCrisesResisted} Adet"
                      },
                      {
                        "label": "Ort. Şiddet",
                        "value": "${willpowerData.averageResistedIntensity.toStringAsFixed(1)}/10"
                      },
                      {
                        "label": "Nöronal Etki",
                        "value": "Direnilen her kriz irade kasınızı kalıcı olarak güçlendirir."
                      },
                    ],
                  );
                },
                valueWidget: Text(
                  "Engellenen: ${willpowerData.totalCrisesResisted} • Şiddet: ${willpowerData.averageResistedIntensity.toStringAsFixed(1)}/10",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBentoCard(
                context: context,
                accentColor: accentColor,
                iconData: Icons.workspace_premium_rounded,
                title: "İrade Performansı",
                onTap: () {
                  showMetricInfoDialog(
                    context,
                    title: "İRADE PERFORMANSI & SKOR",
                    badgeText: "Bütünsel Performans",
                    description:
                        "Dumansız gün sayısı, engellenen kriz şiddetleri ve psikolojik kararlılık indeksinizin dinamik kombinasyonuyla hesaplanan irade puanınızdır.",
                    icon: Icons.workspace_premium_rounded,
                    accentColor: accentColor,
                    keyTakeaways: [
                      {
                        "label": "Mevcut Skor",
                        "value": "${willpowerData.willpowerScore} Puan"
                      },
                      {
                        "label": "Dayanıklılık Seviyesi",
                        "value": willpowerData.resilienceTier
                      },
                      {
                        "label": "Hedef",
                        "value": "1000 Puan ve üzeri 'Usta Zihin' seviyesini temsil eder."
                      },
                    ],
                  );
                },
                valueWidget: Text(
                  "${willpowerData.willpowerScore} Puan • ${willpowerData.resilienceTier}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBentoCard({
    required BuildContext context,
    required Color accentColor,
    required IconData iconData,
    required String title,
    required Widget valueWidget,
    VoidCallback? onTap,
    Widget? subBadge,
  }) {
    final Color cardBg = Colors.white.withValues(alpha: 0.05);
    final Color borderColor = Colors.white.withValues(alpha: 0.1);
    final Color iconColor = accentColor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            constraints: const BoxConstraints(minHeight: 110),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Header Row: Icon + Title
                Row(
                  children: <Widget>[
                    Icon(
                      iconData,
                      size: 16,
                      color: iconColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: Colors.white38,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Value & Optional Badge Area
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: valueWidget,
                    ),
                    if (subBadge != null) ...<Widget>[
                      const SizedBox(height: 4),
                      subBadge,
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Future Savings Projection Card (1 Month / 6 Months / 1 Year Simulator)
class FutureSavingsForecastCard extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const FutureSavingsForecastCard({
    super.key,
    required this.analyticsData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color accentColor = Color(0xFF38BDF8);

    final List<_SavingsStep> steps = <_SavingsStep>[
      _SavingsStep(
        periodLabel: "1 Ay",
        amountStr: analyticsData.formattedFutureSavings30Days,
      ),
      _SavingsStep(
        periodLabel: "6 Ay",
        amountStr: analyticsData.formattedFutureSavings6Months,
      ),
      _SavingsStep(
        periodLabel: "1 Yıl",
        amountStr: analyticsData.formattedFutureSavings1Year,
      ),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "GELECEK TASARRUF PROJEKSİYONU",
              badgeText: "Finansal Birikim",
              description:
                  "Gelecekte tütüne vermeyeceğiniz paranın zaman içinde cebinizde birikecek net tutarının projeksiyonudur.",
              icon: Icons.auto_graph_rounded,
              accentColor: accentColor,
              keyTakeaways: [
                {
                  "label": "1 Ay Sonra",
                  "value": analyticsData.formattedFutureSavings30Days
                },
                {
                  "label": "6 Ay Sonra",
                  "value": analyticsData.formattedFutureSavings6Months
                },
                {
                  "label": "1 Yıl Sonra",
                  "value": analyticsData.formattedFutureSavings1Year
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 0.8,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.auto_graph_rounded,
                              color: accentColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Dumansız Gelecek Projeksiyonu",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Colors.white38,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Horizontal Progress Line with Steps
                Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Positioned(
                      left: 24,
                      right: 24,
                      top: 20,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: accentColor.withValues(alpha: 0.5),
                        ),
                      ),
                    ),

                    // Step Bars
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: steps.map((_SavingsStep step) {
                        return Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                width: 42,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.05),
                                  border: Border.all(
                                    color: accentColor,
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    step.periodLabel,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      color: accentColor,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  step.amountStr,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                    fontFeatures: const <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavingsStep {
  final String periodLabel;
  final String amountStr;

  const _SavingsStep({
    required this.periodLabel,
    required this.amountStr,
  });
}

/// "The Heavy Cost of the Past" Comparison Badge
class HeavyCostOfPastBadge extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const HeavyCostOfPastBadge({
    super.key,
    required this.analyticsData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color accentColor = Color(0xFF38BDF8);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "GELECEĞE DÖNÜŞEN BİRİKİM",
              badgeText: "Finansal Özgürleşme",
              description:
                  "Geçmişte sigaraya aktarılan kaynaklar artık durduruldu. Bundan sonra kazanılan her kuruş doğrudan kişisel hedeflerinize ve geleceğinize yatırılmaktadır.",
              icon: Icons.stars_rounded,
              accentColor: accentColor,
              keyTakeaways: [
                {
                  "label": "Geçmiş Harcama",
                  "value": analyticsData.formattedHistoricalExpenditure
                },
                {
                  "label": "Yatırım Potansiyeli",
                  "value": analyticsData.formattedOpportunityCost
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 0.8,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withValues(alpha: 0.15),
                  ),
                  child: const Icon(
                    Icons.stars_rounded,
                    size: 18,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.white70,
                      ),
                      children: <TextSpan>[
                        const TextSpan(
                          text: "Geçmişte tütüne yaklaşık ",
                        ),
                        TextSpan(
                          text: analyticsData.formattedHistoricalExpenditure,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontFeatures: <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        const TextSpan(
                          text: " harcadınız. Artık bu para geleceğinize akıyor!",
                        ),
                      ],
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
}

