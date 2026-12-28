import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';

class _GuideStepData {
  final IconData heroIcon;
  final Color accent;
  final String badgeTr;
  final String badgeEn;
  final String titleTr;
  final String titleEn;
  final String descTr;
  final String descEn;
  final List<({IconData icon, String titleTr, String titleEn, String subTr, String subEn})> highlights;
  final String quoteTr;
  final String quoteEn;

  const _GuideStepData({
    required this.heroIcon,
    required this.accent,
    required this.badgeTr,
    required this.badgeEn,
    required this.titleTr,
    required this.titleEn,
    required this.descTr,
    required this.descEn,
    required this.highlights,
    required this.quoteTr,
    required this.quoteEn,
  });
}

/// Interactive, motivating App Guide & Pro Tips tutorial screen
/// accessible from Top Bar Menu -> Uygulama & Sistem -> Uygulama Rehberi.
class AppGuideScreen extends ConsumerStatefulWidget {
  const AppGuideScreen({super.key});

  @override
  ConsumerState<AppGuideScreen> createState() => _AppGuideScreenState();
}

class _AppGuideScreenState extends ConsumerState<AppGuideScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  static const List<_GuideStepData> _steps = <_GuideStepData>[
    _GuideStepData(
      heroIcon: Icons.timer_rounded,
      accent: Color(0xFF00E5FF),
      badgeTr: '1 / 5 • ANA KADRAN',
      badgeEn: '1 / 5 • HERO DIAL',
      titleTr: 'Ana Sayaç & Gelişmiş Kronometre',
      titleEn: 'Hero Timer & Precision Chronometer',
      descTr:
          'Ana ekrandaki dairesel kadran sadece süreyi saymaz; senin özgürlük yolculuğunun canlı kalbidir.',
      descEn:
          'The central dial does more than count time—it is the living heartbeat of your smoke-free journey.',
      highlights: <({IconData icon, String titleTr, String titleEn, String subTr, String subEn})>[
        (
          icon: Icons.touch_app_rounded,
          titleTr: 'Sayaca Kısa Dokun → Gelişmiş Kronometre',
          titleEn: 'Tap the Dial → Precision Chronometer',
          subTr: 'Yıl, ay, hafta, gün, saat, dakika ve saniye bazında tam hassasiyetli canlı sayaç açılır.',
          subEn: 'Opens the full-precision live ticker down to exact seconds and calendar breakdown.',
        ),
        (
          icon: Icons.pan_tool_alt_rounded,
          titleTr: 'Sayaca Uzun Bas → Görünüm Stili',
          titleEn: 'Long-Press Dial → Style Options',
          subTr: 'Kadran stilini ve odak görünümünü zevkine göre özelleştirebilirsin.',
          subEn: 'Customize the timer look and focus layout to match your preference.',
        ),
        (
          icon: Icons.radar_rounded,
          titleTr: '4 Köşe Mini Kadran → Canlı Sağlık',
          titleEn: '4 Corner Dials → Live Health Gauges',
          subTr: 'Köşelerdeki halkalara dokunarak o an vücudunda gerçekleşen iyileşmenin detayını gör.',
          subEn: 'Tap any corner gauge to inspect the live biological recovery happening right now.',
        ),
      ],
      quoteTr: 'Geçen her saniye, iradenin sessiz ama sarsılmaz bir zaferidir.',
      quoteEn: 'Every passing second is a quiet, unshakable victory of your will.',
    ),
    _GuideStepData(
      heroIcon: Icons.shield_rounded,
      accent: Color(0xFFEF4444),
      badgeTr: '2 / 5 • KRİZ KALKANI',
      badgeEn: '2 / 5 • CRAVING SHIELD',
      titleTr: 'SOS Butonu: Kısa & Uzun Basma',
      titleEn: 'SOS Button: Tap & Long-Press Modes',
      descTr:
          'Alt barın tam ortasındaki kırmızı SOS butonu iki farklı kurtarıcı moda sahiptir:',
      descEn:
          'The glowing red SOS sphere in the center of the bottom bar has two powerful rescue modes:',
      highlights: <({IconData icon, String titleTr, String titleEn, String subTr, String subEn})>[
        (
          icon: Icons.air_rounded,
          titleTr: 'Kısa Basma → 4-4-4 Nefes Egzersizi',
          titleEn: 'Short Tap → 4-4-4 Breathing Rescue',
          subTr: 'Anlık kriz geldiğinde seni sakinleştiren rehberli nefes egzersizi ve kendi seçtiğin motivasyon nedenlerin açılır.',
          subEn: 'Instantly launches guided breathing plus your personal reasons for quitting.',
        ),
        (
          icon: Icons.edit_note_rounded,
          titleTr: 'Uzun Basma → Kriz Kaydı (Günlük)',
          titleEn: 'Long Press → Craving Log',
          subTr: 'İsteğin hangi saatte, hangi duyguyla geldiğini kaydet. Tetikleyicilerini tanıdıkça onları yenmek çok kolaylaşır.',
          subEn: 'Log when and why a craving struck. Knowing your triggers is half the victory.',
        ),
      ],
      quoteTr: 'Bir sigara isteği sadece 3 dakika sürer. Derin bir nefes al, dalga geçip gidecek!',
      quoteEn: 'A craving peaks and fades in just 3 minutes. Breathe through it—you are stronger.',
    ),
    _GuideStepData(
      heroIcon: Icons.view_carousel_rounded,
      accent: Color(0xFF10B981),
      badgeTr: '3 / 5 • BENTO KARTLARI',
      badgeEn: '3 / 5 • BENTO CARDS',
      titleTr: 'Kaydırılabilir Bento Kartları',
      titleEn: 'Swipeable Bento Metric Cards',
      descTr:
          'Ana ekrandaki 4\'lü metrik kartları sabit değildir—hem yana kaydırabilir hem de her birine dokunabilirsin!',
      descEn:
          'The 2×2 metric cards on your home screen are interactive—swipe horizontally and tap any card!',
      highlights: <({IconData icon, String titleTr, String titleEn, String subTr, String subEn})>[
        (
          icon: Icons.swipe_rounded,
          titleTr: 'Sola / Sağa Kaydır → 2. Sayfayı Keşfet',
          titleEn: 'Swipe Left / Right → Discover Page 2',
          subTr: '1. Sayfada Tasarruf, Ömür, Sigara ve Temiz Nefes; 2. Sayfada Rütben, İrade Serin, Sağlık Oranın ve Hayal Kumbaran bulunur.',
          subEn: 'Page 1 tracks Savings, Life, Cigarettes & Clean Air; Page 2 reveals Rank, Streak, Health % & Dream Chest.',
        ),
        (
          icon: Icons.info_outline_rounded,
          titleTr: 'Her Karta Dokun → Bilimsel Detay',
          titleEn: 'Tap Any Card → Deep Insights',
          subTr: 'Kartlara dokunarak kazancının nasıl hesaplandığını ve vücuduna etkisini gör.',
          subEn: 'Tap any card to explore how your gains are calculated and what they mean for you.',
        ),
      ],
      quoteTr: 'Bu rakamlar sadece veri değil; kendi ellerinle geri kazandığın yeni hayatındır.',
      quoteEn: 'These numbers are not just stats—they are proof of the life you reclaimed.',
    ),
    _GuideStepData(
      heroIcon: Icons.explore_rounded,
      accent: Color(0xFF8B5CF6),
      badgeTr: '4 / 5 • KEŞFET',
      badgeEn: '4 / 5 • EXPLORE',
      titleTr: 'Sağlık, Analiz ve Ödüller',
      titleEn: 'Health, Analytics & Awards',
      descTr:
          'Alt menüdeki sekmelerle iyileşmeni bilimsel olarak takip et, grafiklerini incele ve madalyalarını topla:',
      descEn:
          'Use the bottom tabs to track biological recovery, inspect analytics, and unlock medals:',
      highlights: <({IconData icon, String titleTr, String titleEn, String subTr, String subEn})>[
        (
          icon: Icons.favorite_rounded,
          titleTr: 'Sağlık Sekmesi',
          titleEn: 'Health Tab',
          subTr: '20. dakikadan 15. yıla kadar nabız, oksijen, tat-koku ve akciğer iyileşmelerini canlı takip et.',
          subEn: 'Follow every milestone from 20 minutes to 15 years with live progress bars.',
        ),
        (
          icon: Icons.bar_chart_rounded,
          titleTr: 'Analiz Sekmesi',
          titleEn: 'Analytics Tab',
          subTr: 'Haftalık/yıllık tasarruf projeksiyonları, alım gücü ve kriz yoğunluğu grafiklerini incele.',
          subEn: 'Explore financial projections, purchasing power, and craving pattern charts.',
        ),
        (
          icon: Icons.emoji_events_rounded,
          titleTr: 'Ödüller Sekmesi',
          titleEn: 'Awards Tab',
          subTr: 'Rütbe atladıkça yeni rozetler ve 3D madalya törenleri açılır; başarı kartını sevdiklerinle paylaş!',
          subEn: 'Unlock new ranks, medal ceremonies, and shareable achievement cards!',
        ),
      ],
      quoteTr: 'Her gün bir adım daha ileri; her hafta daha özgür, daha enerjik bir sen!',
      quoteEn: 'Every day a step further; every week a freer, stronger you!',
    ),
    _GuideStepData(
      heroIcon: Icons.auto_awesome_rounded,
      accent: Color(0xFFF5C563),
      badgeTr: '5 / 5 • PRO İPUÇLARI',
      badgeEn: '5 / 5 • PRO TIPS',
      titleTr: 'Gizli Kısayollar & Kişisel Güç',
      titleEn: 'Hidden Shortcuts & Personal Power',
      descTr:
          'Uygulamadan maksimum verim alman için profesyonel kısayollar:',
      descEn:
          'Pro shortcuts designed to make your daily smoke-free routine effortless:',
      highlights: <({IconData icon, String titleTr, String titleEn, String subTr, String subEn})>[
        (
          icon: Icons.account_circle_rounded,
          titleTr: 'Sol Üst Avatar → Günlük Ruh Hali',
          titleEn: 'Top-Left Avatar → Daily Mood Check-in',
          subTr: 'Avatarına dokunup günün modunu kaydet; irade serin güçlensin.',
          subEn: 'Tap your avatar to log how you feel today and grow your willpower streak.',
        ),
        (
          icon: Icons.format_quote_rounded,
          titleTr: 'Üst Başlığa Dokun → Motivasyon Duvarı',
          titleEn: 'Tap Top Greeting → Quote Wall Art',
          subTr: 'İyi Akşamlar / Nefes+ yazısına dokunduğunda ilham veren motivasyon kartı açılır.',
          subEn: 'Tap the top title to reveal full-screen motivational quote wall art.',
        ),
        (
          icon: Icons.notifications_active_rounded,
          titleTr: 'Akıllı Kriz Kalkanı Bildirimleri',
          titleEn: 'Proactive Craving Shield Alerts',
          subTr: 'Seçtiğin kriz saatlerinden ~15 dk önce seni koruyan özel motivasyon bildirimleri gelir.',
          subEn: 'Receive supportive reminders ~15 minutes ahead of your chosen trigger hours.',
        ),
      ],
      quoteTr: 'Bu yolculukta asla yalnız değilsin. Nefes+ her nefesinde yanında!',
      quoteEn: 'You are never alone on this journey. Nefes+ stands with you on every breath!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextOrClose() {
    HapticFeedback.lightImpact();
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  void _previous() {
    if (_currentPage > 0) {
      HapticFeedback.lightImpact();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTr = ref.watch(localeProvider).languageCode == 'tr';
    final _GuideStepData activeStep = _steps[_currentPage];

    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      body: Stack(
        children: <Widget>[
          // Subtle Dynamic Ambient Glow
          AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.55),
                radius: 1.2,
                colors: <Color>[
                  activeStep.accent.withValues(alpha: 0.16),
                  const Color(0xFF0C1220),
                  const Color(0xFF070B14),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: <Widget>[
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        tooltip: isTr ? 'Kapat' : 'Close',
                      ),
                      Expanded(
                        child: Text(
                          isTr ? 'Uygulama Rehberi' : 'App Guide',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // Step Progress Pills
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                  child: Row(
                    children: List<Widget>.generate(_steps.length, (int i) {
                      final bool active = i <= _currentPage;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          height: 3.5,
                          margin: EdgeInsets.only(right: i == _steps.length - 1 ? 0 : 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: active ? activeStep.accent : Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // Swipeable Guide Pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _steps.length,
                    onPageChanged: (int idx) {
                      HapticFeedback.selectionClick();
                      setState(() => _currentPage = idx);
                    },
                    itemBuilder: (BuildContext context, int index) {
                      final _GuideStepData step = _steps[index];
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            // Hero Icon & Badge
                            Center(
                              child: Column(
                                children: <Widget>[
                                  Container(
                                    width: 78,
                                    height: 78,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: step.accent.withValues(alpha: 0.16),
                                      border: Border.all(
                                        color: step.accent.withValues(alpha: 0.6),
                                        width: 1.5,
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: step.accent.withValues(alpha: 0.28),
                                          blurRadius: 24,
                                        ),
                                      ],
                                    ),
                                    child: Icon(step.heroIcon, size: 36, color: step.accent),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: step.accent.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: step.accent.withValues(alpha: 0.45)),
                                    ),
                                    child: Text(
                                      isTr ? step.badgeTr : step.badgeEn,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        color: step.accent,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              isTr ? step.titleTr : step.titleEn,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.22,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isTr ? step.descTr : step.descEn,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                color: Colors.white70,
                                height: 1.48,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Highlight Cards
                            ...step.highlights.map((item) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.045),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: step.accent.withValues(alpha: 0.26),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: step.accent.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Icon(item.icon, size: 19, color: step.accent),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            isTr ? item.titleTr : item.titleEn,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            isTr ? item.subTr : item.subEn,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color: Colors.white70,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: 6),
                            // Motivational Callout Banner
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: <Color>[
                                    step.accent.withValues(alpha: 0.18),
                                    step.accent.withValues(alpha: 0.06),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: step.accent.withValues(alpha: 0.42)),
                              ),
                              child: Row(
                                children: <Widget>[
                                  Icon(Icons.local_fire_department_rounded, size: 18, color: step.accent),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isTr ? step.quoteTr : step.quoteEn,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        height: 1.38,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Navigation Controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                  child: Row(
                    children: <Widget>[
                      if (_currentPage > 0) ...<Widget>[
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                          ),
                          child: IconButton(
                            onPressed: _previous,
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _nextOrClose,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: activeStep.accent,
                              foregroundColor: const Color(0xFF070B14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              _currentPage == _steps.length - 1
                                  ? (isTr ? 'Hazırım, Başlayalım! ✨' : 'Got It, Let\'s Go! ✨')
                                  : (isTr ? 'Devam Et →' : 'Next →'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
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
        ],
      ),
    );
  }
}
