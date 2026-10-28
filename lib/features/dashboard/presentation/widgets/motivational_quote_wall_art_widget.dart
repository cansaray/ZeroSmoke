import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

final List<Map<String, String>> kMotivationalQuotes = const <Map<String, String>>[
  <String, String>{
    "quote": "Bıraktığın her sigara, akciğerine verilen en güzel sözdür.",
    "author": "Biyolojik İyileşme Notu"
  },
  <String, String>{
    "quote": "Gelecek, bugün ne yaptığına bağlıdır. İradene sahip çık.",
    "author": "İrade Rehberi"
  },
  <String, String>{
    "quote": "İrade zihnin kasıdır. Geçen her saniye onu daha da güçlendiriyorsun.",
    "author": "Nörolojik Yenilenme"
  },
  <String, String>{
    "quote": "Sen dumanı değil, özgürce nefes almayı ve yaşamayı seçtin.",
    "author": "Temiz Nefes Ailesi"
  },
  <String, String>{
    "quote": "Zor anlar geçicidir, ama başarma gururu ömür boyu sürer.",
    "author": "Karakter & Disiplin"
  },
  <String, String>{
    "quote": "Kendi hikayenin kahramanı ol. Dumanın seni yönetmesine izin verme.",
    "author": "Özgür Savaşçı"
  },
  <String, String>{
    "quote": "Vücudun senin tek evindir. Onu koruduğun her dakika için sana minnettar.",
    "author": "Hücresel Sağlık"
  },
  <String, String>{
    "quote": "İstek bir dalga gibidir; yükselir, tepe noktasına ulaşır ve geçer. Sadece dalgayı izle.",
    "author": "Farkındalık (Mindfulness)"
  },
  <String, String>{
    "quote": "Bugün katlandığın zorluk, yarın sahip olacağın en büyük özgürlüktür.",
    "author": "Kişisel Zafer"
  },
  <String, String>{
    "quote": "En uzun yolculuklar tek bir kararla başlar. Sen o kararı çoktan verdin.",
    "author": "Başlangıç Ruhu"
  },
  <String, String>{
    "quote": "Kalbin ve akciğerlerin şu an senin için durmaksızın yenileniyor.",
    "author": "Klinik Arınma"
  },
  <String, String>{
    "quote": "Bir kriz hissi geldiğinde derin bir nefes al ve 10'a kadar say. Kontrol sende.",
    "author": "Nefes+ İrade Destek"
  },
  <String, String>{
    "quote": "Kendine verdiğin söz, dünyadaki en değerli sözdür. Onu tutmaya devam et.",
    "author": "İçsel Güç"
  },
  <String, String>{
    "quote": "Dumansız geçen her saat, ömrüne eklenen taze dakikalardır.",
    "author": "Biyolojik Yaşam Kazanımı"
  },
  <String, String>{
    "quote": "Başarı, pes etmek istendiği anda devam edebilme iradesidir.",
    "author": "Zihinsel Dayanıklılık"
  },
];

class MotivationalQuoteWallArtWidget extends StatefulWidget {
  final Color accentColor;
  final VoidCallback onClose;

  const MotivationalQuoteWallArtWidget({
    super.key,
    required this.accentColor,
    required this.onClose,
  });

  @override
  State<MotivationalQuoteWallArtWidget> createState() =>
      _MotivationalQuoteWallArtWidgetState();
}

class _MotivationalQuoteWallArtWidgetState
    extends State<MotivationalQuoteWallArtWidget> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = math.Random().nextInt(kMotivationalQuotes.length);
  }

  void _nextRandomQuote() {
    HapticFeedback.lightImpact();
    setState(() {
      int nextIndex = math.Random().nextInt(kMotivationalQuotes.length);
      if (nextIndex == _currentIndex && kMotivationalQuotes.length > 1) {
        nextIndex = (nextIndex + 1) % kMotivationalQuotes.length;
      }
      _currentIndex = nextIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> current = kMotivationalQuotes[_currentIndex];

    return GestureDetector(
      onTap: _nextRandomQuote,
      child: Center(
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F141C).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: widget.accentColor.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: widget.accentColor.withValues(alpha: 0.18),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Top Row: Quote Icon + Close Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: widget.accentColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.format_quote_rounded,
                          color: widget.accentColor,
                          size: 22,
                        ),
                      ),
                      Row(
                        children: <Widget>[
                          Text(
                            "MOTİVASYON DUVARI",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: widget.accentColor,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              widget.onClose();
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white70,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Middle Section: Animated Quote & Author
                  Expanded(
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.92, end: 1.0)
                                  .animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: Column(
                          key: ValueKey<int>(_currentIndex),
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                "“${current['quote']}”",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.45,
                                  letterSpacing: 0.2,
                                  shadows: <Shadow>[
                                    Shadow(
                                      color: widget.accentColor.withValues(alpha: 0.4),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                "— ${current['author']}",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: widget.accentColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom Action: Shuffle & Return
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      TextButton.icon(
                        onPressed: _nextRandomQuote,
                        icon: Icon(
                          Icons.shuffle_rounded,
                          size: 14,
                          color: widget.accentColor,
                        ),
                        label: Text(
                          "Başka Söz",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: widget.accentColor,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          widget.onClose();
                        },
                        icon: const Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: Colors.white,
                        ),
                        label: Text(
                          "Sayaca Dön",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.accentColor.withValues(alpha: 0.25),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: widget.accentColor.withValues(alpha: 0.5),
                              width: 1,
                            ),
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
      ),
    );
  }
}
