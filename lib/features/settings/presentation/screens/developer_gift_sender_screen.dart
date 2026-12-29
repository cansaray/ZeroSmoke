import 'dart:io';

import 'package:flutter/foundation.dart';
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
  final String subtitle;
  final String assetPath;
  final Color accentColor;

  const _GiftCardTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.accentColor,
  });
}

/// Hidden Developer Mode (5-tap unlock in AboutScreen) for 1-tap sharing of
/// New Year 2027 greeting cards in their original full resolution.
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
      subtitle: 'Logolu • 2027',
      assetPath: 'assets/images/gift_cards/card_midnight_gold_2027.jpg',
      accentColor: NewYear2027Service.champagneGold,
    ),
    _GiftCardTemplate(
      id: 'crimson_gold',
      title: 'Kırmızı Altın',
      subtitle: 'Logolu • 2027',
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
      final Uint8List bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final String fileName = 'nefesplus_2027_${template.id}.jpg';

      if (kIsWeb) {
        await Share.shareXFiles(<XFile>[
          XFile.fromData(bytes, name: fileName, mimeType: 'image/jpeg'),
        ]);
      } else {
        final Directory tempDir = await getTemporaryDirectory();
        final File file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(bytes, flush: true);
        await Share.shareXFiles(<XFile>[XFile(file.path)]);
      }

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
                'Yılbaşı Tebrik Kartları',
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Subtle Header Hint
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.touch_app_rounded,
                      size: 16,
                      color: NewYear2027Service.champagneGold,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Bir karta dokunun; tam boyutlu orijinal görsel doğrudan paylaşılır.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Compact Equal Square Thumbnails (1:1) Side by Side
              Row(
                children: List<Widget>.generate(_templates.length, (int i) {
                  final _GiftCardTemplate t = _templates[i];
                  final bool isBusy = _sharingCardId == t.id;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i == 0 ? 7 : 0,
                        left: i == 1 ? 7 : 0,
                      ),
                      child: GestureDetector(
                        onTap: () => _shareCardDirectly(t),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF101726),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: t.accentColor.withValues(alpha: isBusy ? 0.85 : 0.42),
                              width: 1.2,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: t.accentColor.withValues(alpha: 0.14),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              AspectRatio(
                                aspectRatio: 1.0,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: <Widget>[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.asset(
                                        t.assetPath,
                                        fit: BoxFit.cover,
                                        alignment: const Alignment(0.0, -0.15),
                                      ),
                                    ),
                                    // Subtle top-right share pill icon
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF070B14).withValues(alpha: 0.72),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: t.accentColor.withValues(alpha: 0.65),
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.send_rounded,
                                          size: 13,
                                          color: t.accentColor,
                                        ),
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
                                            strokeWidth: 2.4,
                                            color: NewYear2027Service.champagneGold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: t.accentColor.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 22),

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
