import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zero_smoke/core/navigation/navigation_provider.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/new_year_midnight_celebration.dart';

class _GiftCardTemplate {
  final String id;
  final String title;
  final String assetPath;
  final Color accentColor;

  const _GiftCardTemplate({
    required this.id,
    required this.title,
    required this.assetPath,
    required this.accentColor,
  });
}

/// Hidden Developer Mode (5-tap unlock in AboutScreen) for 1-tap sharing of
/// New Year 2027 greeting cards directly as clean images (user adds link manually).
class DeveloperGiftSenderScreen extends StatefulWidget {
  const DeveloperGiftSenderScreen({super.key});

  @override
  State<DeveloperGiftSenderScreen> createState() => _DeveloperGiftSenderScreenState();
}

class _DeveloperGiftSenderScreenState extends State<DeveloperGiftSenderScreen> {
  static const List<_GiftCardTemplate> _templates = <_GiftCardTemplate>[
    _GiftCardTemplate(
      id: 'midnight_gold',
      title: 'Gece Altın',
      assetPath: 'assets/images/gift_cards/card_midnight_gold_2027.jpg',
      accentColor: NewYear2027Service.champagneGold,
    ),
    _GiftCardTemplate(
      id: 'crimson_gold',
      title: 'Kırmızı Altın',
      assetPath: 'assets/images/gift_cards/card_crimson_gold_2027.jpg',
      accentColor: Color(0xFFE11D48),
    ),
  ];

  String? _sharingCardId;
  int _sentCount = 0;

  Future<void> _shareCardDirectly(_GiftCardTemplate template) async {
    if (_sharingCardId != null) return;
    HapticFeedback.mediumImpact();

    setState(() => _sharingCardId = template.id);
    try {
      final ByteData data = await rootBundle.load(template.assetPath);
      final Directory tempDir = await getTemporaryDirectory();
      final File file = File('${tempDir.path}/nefesplus_2027_${template.id}.jpg');
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );

      await Share.shareXFiles(<XFile>[XFile(file.path)]);

      if (mounted) {
        setState(() => _sentCount++);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Paylaşım hatası: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sharingCardId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NewYear2027Service.midnightBgTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: <Widget>[
            const Icon(
              Icons.card_giftcard_rounded,
              color: NewYear2027Service.champagneGold,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Hediye Kartları',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          if (_sentCount > 0)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: NewYear2027Service.emeraldWin.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NewYear2027Service.emeraldWin),
                ),
                child: Text(
                  '$_sentCount gönderildi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: NewYear2027Service.emeraldWin,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Göndermek istediğin kartın üzerine dokun',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: NewYear2027Service.champagneGold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kart birebir yüksek çözünürlüklü görsel olarak paylaşılır; linki WhatsApp açıklamasına ekleyebilirsin.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: Colors.white60,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),

              // Two Full-Focus Tap-to-Share Cards
              Expanded(
                child: Row(
                  children: List<Widget>.generate(_templates.length, (int i) {
                    final _GiftCardTemplate t = _templates[i];
                    final bool isBusy = _sharingCardId == t.id;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i == 0 ? 12 : 0),
                        child: GestureDetector(
                          onTap: () => _shareCardDirectly(t),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: t.accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: t.accentColor.withValues(alpha: 0.55),
                                width: 1.4,
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: t.accentColor.withValues(alpha: 0.18),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: Column(
                              children: <Widget>[
                                Expanded(
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: <Widget>[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Image.asset(
                                          t.assetPath,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      if (isBusy)
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.55),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: NewYear2027Service.champagneGold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Icon(
                                      Icons.send_rounded,
                                      size: 14,
                                      color: t.accentColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        t.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 18),

              // Midnight 2027 Countdown & Celebration Preview Trigger
              Consumer(
                builder: (BuildContext context, WidgetRef ref, _) {
                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.heavyImpact();
                        ref.read(navigationIndexProvider.notifier).state = 0;
                        ref.read(previewMidnight2027Provider.notifier).state = true;
                        Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFFE59E),
                        backgroundColor: NewYear2027Service.champagneGold.withValues(alpha: 0.12),
                        side: BorderSide(color: NewYear2027Service.champagneGold.withValues(alpha: 0.65)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.celebration_rounded, size: 19),
                      label: Text(
                        'Son 10 Saniye & 2027 Kutlamasını Önizle',
                        style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
