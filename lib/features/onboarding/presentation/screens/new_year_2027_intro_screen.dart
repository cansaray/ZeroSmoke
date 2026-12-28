import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/services/audio_service.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';

/// 5-Act Cinematic & Persuasive "Hoş Geldin 2027" New Year Gift Experience
/// featuring the live "2027 → 2028 Two Paths" calculator, body recovery timeline,
/// myth-busting persuasion cards, and Kadir's personal gift letter.
class NewYear2027IntroScreen extends ConsumerStatefulWidget {
  final void Function(BuildContext introContext) onComplete;

  const NewYear2027IntroScreen({
    super.key,
    required this.onComplete,
  });

  @override
  ConsumerState<NewYear2027IntroScreen> createState() => _NewYear2027IntroScreenState();
}

class _NewYear2027IntroScreenState extends ConsumerState<NewYear2027IntroScreen>
    with TickerProviderStateMixin {
  static const int _totalActs = 5;
  int _act = 0; // 0: Welcome, 1: 2028 Two-Paths, 2: Body Timeline, 3: Myth vs Reality, 4: Gift Letter
  double _selectedPacks = 1.0;
  bool _showContinuePath = false;

  late final AnimationController _starfieldController;
  late final AnimationController _pulseController;
  late final ConfettiController _confettiController;
  late final ScrollController _scrollController;
  final List<_GoldSpark> _sparks = <_GoldSpark>[];
  bool _canScrollMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_updateScrollHint);
    _starfieldController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _confettiController = ConfettiController(duration: const Duration(seconds: 3));

    final math.Random rnd = math.Random(2027);
    for (int i = 0; i < 36; i++) {
      _sparks.add(_GoldSpark(rnd));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollHint());
  }

  void _updateScrollHint() {
    if (!mounted || !_scrollController.hasClients) return;
    final ScrollPosition pos = _scrollController.position;
    final bool hasMore = pos.maxScrollExtent > 16 && (pos.maxScrollExtent - pos.pixels) > 16;
    if (hasMore != _canScrollMore) {
      setState(() => _canScrollMore = hasMore);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollHint);
    _scrollController.dispose();
    _starfieldController.dispose();
    _pulseController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _goToAct(int nextAct) {
    HapticFeedback.lightImpact();
    setState(() {
      _act = nextAct;
      _canScrollMore = false;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollHint());
    if (nextAct == _totalActs - 1) {
      _confettiController.play();
      unawaited(ref.read(audioServiceProvider).playCelebrationApplause());
    } else {
      unawaited(ref.read(audioServiceProvider).playTransitionChime());
    }
  }

  Future<void> _finish({bool sealPledge = false}) async {
    HapticFeedback.heavyImpact();
    if (sealPledge) {
      unawaited(ref.read(audioServiceProvider).playSuccessSound());
      await NewYear2027Service.sealPledge(dailyPacks: _selectedPacks);
    }
    await NewYear2027Service.markIntroSeen();
    if (mounted) {
      widget.onComplete(context);
    }
  }

  String _currentCtaLabel(bool isTr) {
    switch (_act) {
      case 0:
        return isTr ? '2028 Simülasyonunu Gör →' : 'See Your 2028 Projection →';
      case 1:
        return isTr ? 'Vücudundaki Mucizeyi Gör →' : 'See Your Body Heal →';
      case 2:
        return isTr ? '3 Büyük Yanılgıyı Gör →' : 'See 3 Common Myths →';
      case 3:
        return isTr ? 'Yeni Yıl Hediyeni Aç 🎁' : 'Open Your New Year Gift 🎁';
      default:
        return isTr ? '2027\'ye Dumansız Başla ✨' : 'Start 2027 Smoke-Free ✨';
    }
  }

  void _onPrimaryCtaPressed() {
    if (_act < _totalActs - 1) {
      _goToAct(_act + 1);
    } else {
      unawaited(_finish(sealPledge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTr = ref.watch(localeProvider).languageCode == 'tr';
    final Projection2028 proj = NewYear2027Service.calculate2028Projection(
      dailyPacks: _selectedPacks,
    );

    return Scaffold(
      backgroundColor: NewYear2027Service.midnightBgTop,
      body: Stack(
        children: <Widget>[
          // Midnight Gold Deep Sky Background
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -0.45),
                radius: 1.25,
                colors: <Color>[
                  Color(0xFF1A1E2E),
                  NewYear2027Service.midnightBgBottom,
                  NewYear2027Service.midnightBgTop,
                ],
              ),
            ),
          ),

          // Drifting Gold Starlight Particles
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _starfieldController,
                  builder: (BuildContext context, _) {
                    return CustomPaint(
                      painter: _GoldStarfieldPainter(
                        sparks: _sparks,
                        progress: _starfieldController.value,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Celebratory Confetti Cannon on Act 3
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 24,
              gravity: 0.18,
              colors: const <Color>[
                NewYear2027Service.champagneGold,
                NewYear2027Service.warmGold,
                NewYear2027Service.emeraldWin,
                Colors.white,
              ],
            ),
          ),

          SafeArea(
            child: Column(
              children: <Widget>[
                // Top Progress & Skip Bar (5 persuasive acts)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                  child: Row(
                    children: <Widget>[
                      if (_act > 0)
                        IconButton(
                          onPressed: () => _goToAct(_act - 1),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white70),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        )
                      else
                        const SizedBox(width: 6),
                      Expanded(
                        child: Row(
                          children: List<Widget>.generate(_totalActs, (int i) {
                            final bool active = i <= _act;
                            return Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                height: 3.5,
                                margin: EdgeInsets.only(right: i == _totalActs - 1 ? 0 : 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: active
                                      ? NewYear2027Service.champagneGold
                                      : Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => unawaited(_finish(sealPledge: false)),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        child: Text(
                          isTr ? 'Geç' : 'Skip',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Act Content (sized to fit without scrolling on standard phones, scrollable fallback for small screens)
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: KeyedSubtree(
                      key: ValueKey<int>(_act),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                        child: _buildCurrentAct(isTr, proj),
                      ),
                    ),
                  ),
                ),

                // Sticky Bottom CTA Bar (Always visible on every act!)
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        NewYear2027Service.midnightBgTop.withValues(alpha: 0.0),
                        NewYear2027Service.midnightBgTop.withValues(alpha: 0.92),
                        NewYear2027Service.midnightBgTop,
                      ],
                    ),
                  ),
                  child: _buildGoldCtaButton(
                    label: _currentCtaLabel(isTr),
                    onTap: _onPrimaryCtaPressed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentAct(bool isTr, Projection2028 proj) {
    switch (_act) {
      case 0:
        return _buildAct1Welcome(isTr);
      case 1:
        return _buildAct2TwoPaths(isTr, proj);
      case 2:
        return _buildAct3BodyMiracle(isTr);
      case 3:
        return _buildAct4TruthVsMyth(isTr, proj);
      default:
        return _buildAct5GiftLetter(isTr, proj);
    }
  }

  Widget _buildAct1Welcome(bool isTr) {
    return Column(
      children: <Widget>[
        const SizedBox(height: 22),
        // Glowing 2027 Crest
        AnimatedBuilder(
          animation: _pulseController,
          builder: (BuildContext context, Widget? child) {
            final double glow = 0.25 + (_pulseController.value * 0.25);
            return Container(
              width: 152,
              height: 152,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    NewYear2027Service.champagneGold.withValues(alpha: 0.28),
                    NewYear2027Service.warmGold.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
                border: Border.all(
                  color: NewYear2027Service.champagneGold.withValues(alpha: 0.65),
                  width: 1.6,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: NewYear2027Service.champagneGold.withValues(alpha: glow),
                    blurRadius: 34,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.auto_awesome_rounded,
                color: NewYear2027Service.champagneGold,
                size: 32,
              ),
              const SizedBox(height: 4),
              Text(
                '2027',
                style: GoogleFonts.rajdhani(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.0,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: NewYear2027Service.champagneGold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: NewYear2027Service.champagneGold.withValues(alpha: 0.45),
            ),
          ),
          child: Text(
            isTr ? '✨ YENİ YIL ÖZEL HEDİYESİ ✨' : '✨ NEW YEAR SPECIAL GIFT ✨',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: NewYear2027Service.champagneGold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          isTr
              ? '2026\'nın dumanını\ngeride bırakmaya hazır mısın?'
              : 'Ready to leave the smoke\nof 2026 behind?',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          isTr
              ? 'Yeni bir yıl, tertemiz bir sayfa. Sadece 10 saniyede 2028\'e kadar sigarayı bırakırsan neler kazanacağını ve devam edersen neler kaybedeceğini gör.'
              : 'A brand new year, a clean slate. In just 10 seconds, see what you gain by 2028 if you quit—and what slips away if you continue.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            color: Colors.white70,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildAct2TwoPaths(bool isTr, Projection2028 proj) {
    final NumberFormat moneyFmt = NumberFormat('#,##0', isTr ? 'tr_TR' : 'en_US');
    final String formattedMoney = moneyFmt.format(proj.yearlyMoneyTry.round());
    final String formattedCigs = moneyFmt.format(proj.yearlyCigarettes);
    final String formattedDays = isTr
        ? proj.lifeRegainedDays.toStringAsFixed(1).replaceAll('.', ',')
        : proj.lifeRegainedDays.toStringAsFixed(1);
    final String formattedAir = moneyFmt.format(proj.cleanAirLiters);

    final Color activeColor =
        _showContinuePath ? NewYear2027Service.smokeCrimson : NewYear2027Service.emeraldWin;
    final List<({String label, double packs})> packPresets = <({String label, double packs})>[
      (label: isTr ? '½ Paket' : '½ Pack', packs: 0.5),
      (label: isTr ? '1 Paket' : '1 Pack', packs: 1.0),
      (label: isTr ? '1,5 Paket' : '1.5 Packs', packs: 1.5),
      (label: isTr ? '2 Paket' : '2 Packs', packs: 2.0),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Center(
          child: Text(
            isTr ? '2027 → 2028 İKİ YOL' : '2027 → 2028 TWO PATHS',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: NewYear2027Service.champagneGold,
              letterSpacing: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Center(
          child: Text(
            isTr ? '1 Paket = 130 ₺ ile 1 Yıllık Fark' : '1-Year Impact at 130 ₺ / Pack',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Daily Pack Quick Selector
        Row(
          children: packPresets.map((({String label, double packs}) preset) {
            final bool selected = _selectedPacks == preset.packs;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedPacks = preset.packs);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: preset == packPresets.last ? 0 : 6),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: selected
                        ? NewYear2027Service.champagneGold.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: selected
                          ? NewYear2027Service.champagneGold
                          : Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      preset.label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: selected ? NewYear2027Service.champagneGold : Colors.white70,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 9),

        // Path Toggle: Quit vs Continue
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _showContinuePath = false);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: !_showContinuePath
                          ? NewYear2027Service.emeraldWin.withValues(alpha: 0.22)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: !_showContinuePath
                            ? NewYear2027Service.emeraldWin
                            : Colors.transparent,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isTr ? '✨ Bırakırsan' : '✨ If You Quit',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: !_showContinuePath ? NewYear2027Service.emeraldWin : Colors.white60,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _showContinuePath = true);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _showContinuePath
                          ? NewYear2027Service.smokeCrimson.withValues(alpha: 0.22)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: _showContinuePath
                            ? NewYear2027Service.smokeCrimson
                            : Colors.transparent,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isTr ? '🌫️ Devam Edersen' : '🌫️ If You Continue',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _showContinuePath ? NewYear2027Service.smokeCrimson : Colors.white60,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Hero Money Impact Card (Compact)
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                activeColor.withValues(alpha: 0.22),
                Colors.black.withValues(alpha: 0.35),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: activeColor.withValues(alpha: 0.55), width: 1.3),
          ),
          child: Column(
            children: <Widget>[
              Text(
                _showContinuePath
                    ? (isTr ? '2028\'E KADAR DUMAN OLUP UÇACAK PARA' : 'MONEY BURNED IN SMOKE BY 2028')
                    : (isTr ? '2028\'E KADAR CEBİNDE KALACAK TASARRUF' : 'CASH SAVED IN YOUR POCKET BY 2028'),
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.white70,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${_showContinuePath ? '-' : '+'}$formattedMoney ₺',
                style: GoogleFonts.rajdhani(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: _showContinuePath ? NewYear2027Service.smokeCrimson : NewYear2027Service.champagneGold,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _showContinuePath
                      ? (isTr ? 'Karşılığı: Sadece kül ve duman' : 'Return: Nothing but ash & smoke')
                      : '🎁 ${proj.equivalentReward(isTurkish: isTr)}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 3 Compact Impact Rows (all visible without scrolling)
        _buildImpactTile(
          icon: Icons.smoke_free_rounded,
          color: activeColor,
          title: _showContinuePath
              ? (isTr ? 'Ciğerlerine Gidecek Sigara' : 'Cigarettes Inhaled')
              : (isTr ? 'İçilmeyecek Sigara' : 'Cigarettes Avoided'),
          value: '$formattedCigs ${isTr ? 'Adet' : 'Sticks'}',
          sub: _showContinuePath
              ? (isTr ? '≈ ${proj.tarGramsAvoided} g katran yükü' : '≈ ${proj.tarGramsAvoided} g tar load')
              : (isTr ? '${proj.tarGramsAvoided} g katrandan kurtuluş' : '${proj.tarGramsAvoided} g tar avoided'),
        ),
        const SizedBox(height: 6),
        _buildImpactTile(
          icon: Icons.favorite_rounded,
          color: activeColor,
          title: _showContinuePath
              ? (isTr ? 'Yaşam Süresinden Kayıp' : 'Life Expectancy Lost')
              : (isTr ? 'Kazanılan Sağlıklı Ömür' : 'Healthy Life Regained'),
          value: '${_showContinuePath ? '-' : '+'}$formattedDays ${isTr ? 'Gün' : 'Days'}',
          sub: _showContinuePath
              ? (isTr ? 'Yüksek kalp & damar stresi' : 'Elevated cardiovascular stress')
              : (isTr ? 'Kalp krizi riski %50 azalır' : 'Heart disease risk drops 50%'),
        ),
        const SizedBox(height: 6),
        _buildImpactTile(
          icon: Icons.air_rounded,
          color: activeColor,
          title: _showContinuePath
              ? (isTr ? 'Dumanla Kirlenen Nefes' : 'Smoke-Polluted Breath')
              : (isTr ? 'Temiz Oksijen Kazancı' : 'Clean Oxygen Gained'),
          value: '$formattedAir L',
          sub: _showContinuePath
              ? (isTr ? 'Azalan akciğer kapasitesi' : 'Reduced lung capacity')
              : (isTr ? 'Daha derin nefes, yüksek enerji' : 'Deeper breath, higher energy'),
        ),
      ],
    );
  }

  Widget _buildAct3BodyMiracle(bool isTr) {
    final List<({String time, String title, String desc, Color color, IconData icon})> timeline =
        <({String time, String title, String desc, Color color, IconData icon})>[
      (
        time: isTr ? '20 DAKİKA' : '20 MINUTES',
        title: isTr ? 'Kalp Atışın & Tansiyonun Normale Döner' : 'Heart Rate & Blood Pressure Drop',
        desc: isTr ? 'Bıraktığın an vücudun kendini onarmaya başlar.' : 'Healing begins almost immediately.',
        color: const Color(0xFF00E5FF),
        icon: Icons.favorite_rounded,
      ),
      (
        time: isTr ? '24 SAAT' : '24 HOURS',
        title: isTr ? 'Karbonmonoksit Tamamen Atılır' : 'Carbon Monoxide Cleared',
        desc: isTr ? 'Kanındaki oksijen seviyesi normale yükselir, baş ağrın hafifler.' : 'Oxygen levels normalize.',
        color: const Color(0xFF10B981),
        icon: Icons.air_rounded,
      ),
      (
        time: isTr ? '48 SAAT' : '48 HOURS',
        title: isTr ? 'Tat ve Koku Duyun Yeniden Canlanır' : 'Taste & Smell Return',
        desc: isTr ? 'Yemeklerin gerçek tadını, sabah havasının kokusunu yeniden hissedersin.' : 'Food and fresh air come alive.',
        color: NewYear2027Service.champagneGold,
        icon: Icons.spa_rounded,
      ),
      (
        time: isTr ? '72 SAAT' : '72 HOURS',
        title: isTr ? 'Nefes Almak Belirgin Şekilde Kolaylaşır' : 'Breathing Gets Effortless',
        desc: isTr ? 'Bronşlar gevşer, merdiven çıkarken enerjinin arttığını fark edersin.' : 'Bronchial tubes relax and energy surges.',
        color: const Color(0xFF8B5CF6),
        icon: Icons.bolt_rounded,
      ),
      (
        time: isTr ? '1 YIL (2028)' : '1 YEAR (2028)',
        title: isTr ? 'Kalp Krizi Riskin %50 Azalır!' : 'Heart Disease Risk Drops 50%!',
        desc: isTr ? '2028\'e bambaşka, gençleşmiş bir bedenle girersin.' : 'Enter 2028 with a renewed heart.',
        color: const Color(0xFFF43F5E),
        icon: Icons.shield_rounded,
      ),
    ];

    return Column(
      children: <Widget>[
        Text(
          isTr ? 'BİYOLOJİK MUCİZE' : 'BIOLOGICAL MIRACLE',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: NewYear2027Service.champagneGold,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isTr ? 'Bıraktığın An Başlayan Değişim' : 'Healing Starts in 20 Minutes',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        ...timeline.map((item) {
          return Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.045),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: item.color.withValues(alpha: 0.32)),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, size: 17, color: item.color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            item.time,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: item.color,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        item.desc,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAct4TruthVsMyth(bool isTr, Projection2028 proj) {
    final NumberFormat moneyFmt = NumberFormat('#,##0', isTr ? 'tr_TR' : 'en_US');
    final String formattedMoney = moneyFmt.format(proj.yearlyMoneyTry.round());
    final String formattedCigs = moneyFmt.format(proj.yearlyCigarettes);

    final List<({String myth, String truth})> cards = <({String myth, String truth})>[
      (
        myth: isTr ? '“Stresimi alıyor, beni rahatlatıyor.”' : '“It relieves my stress.”',
        truth: isTr
            ? 'Nikotin stresi azaltmaz; sadece bir önceki sigaranın yarattığı yoksunluk gerginliğini 20 dakikalığına susturur. Gerçek huzur dumansız zihindedir.'
            : 'Nicotine only silences withdrawal tension from the previous cigarette. True calm is smoke-free.',
      ),
      (
        myth: isTr ? '“Günde bir paketten ne olacak?”' : '“One pack a day is not that much.”',
        truth: isTr
            ? 'Yılda $formattedCigs sigara, ${proj.tarGramsAvoided} gram katran ve cebinden çıkan $formattedMoney ₺! Bu parayla her yıl hayalini gerçekleştirebilirsin.'
            : 'That is $formattedCigs cigarettes, ${proj.tarGramsAvoided}g of tar, and $formattedMoney ₺ burned every year!',
      ),
      (
        myth: isTr ? '“Şimdi zamanı değil, yarın bırakırım.”' : '“Not today, I will quit tomorrow.”',
        truth: isTr
            ? '“Yarın” bağımlılığın en sevdiği bahanedir. En kolay, en güçlü ve en unutulmaz başlangıç tam şu an: 2027!'
            : '“Tomorrow” is addiction’s favorite excuse. The strongest day to reclaim your life is today.',
      ),
    ];

    return Column(
      children: <Widget>[
        Text(
          isTr ? 'GERÇEKLERLE YÜZLEŞME' : 'MYTH VS. REALITY',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: NewYear2027Service.champagneGold,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isTr ? 'Kendine Söylediğin 3 Yalan' : '3 Excuses Holding You Back',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        ...cards.map((item) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.045),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: NewYear2027Service.champagneGold.withValues(alpha: 0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.cancel_rounded, size: 16, color: NewYear2027Service.smokeCrimson),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.myth,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: NewYear2027Service.smokeCrimson,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_rounded, size: 16, color: NewYear2027Service.emeraldWin),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.truth,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildImpactTile({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(6.5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: GoogleFonts.rajdhani(
              fontSize: 17.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAct5GiftLetter(bool isTr, Projection2028 proj) {
    return Column(
      children: <Widget>[
        const SizedBox(height: 16),
        Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: NewYear2027Service.champagneGold.withValues(alpha: 0.18),
            border: Border.all(color: NewYear2027Service.champagneGold, width: 1.6),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: NewYear2027Service.champagneGold.withValues(alpha: 0.35),
                blurRadius: 24,
              ),
            ],
          ),
          child: const Icon(
            Icons.card_giftcard_rounded,
            size: 40,
            color: NewYear2027Service.champagneGold,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          isTr
              ? 'Sana Özel\nYeni Yıl Hediyesi'
              : 'Your Special\nNew Year Gift',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.22,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                NewYear2027Service.champagneGold.withValues(alpha: 0.16),
                Colors.white.withValues(alpha: 0.04),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: NewYear2027Service.champagneGold.withValues(alpha: 0.45),
            ),
          ),
          child: Text(
            isTr
                ? 'Bu yıl kendine verebileceğin en büyük hediye: Temiz bir nefes ve özgür bir hayat.\n\n2027\'de aldığın bu kararla 2028\'e daha zengin, daha enerjik ve daha sağlıklı girmeye hazırsın!'
                : 'The greatest gift you can give yourself this year is a clean breath and a free life.\n\nWith the decision you make in 2027, you are ready to enter 2028 richer, stronger, and healthier!',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14.5,
              color: Colors.white.withValues(alpha: 0.92),
              height: 1.55,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildGoldCtaButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: <Color>[
              NewYear2027Service.champagneGold,
              NewYear2027Service.warmGold,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: NewYear2027Service.champagneGold.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0A0D14),
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldSpark {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;

  _GoldSpark(math.Random rnd)
      : x = rnd.nextDouble(),
        y = rnd.nextDouble(),
        size = 1.2 + rnd.nextDouble() * 2.6,
        speed = 0.25 + rnd.nextDouble() * 0.75,
        opacity = 0.25 + rnd.nextDouble() * 0.65;
}

class _GoldStarfieldPainter extends CustomPainter {
  final List<_GoldSpark> sparks;
  final double progress;

  _GoldStarfieldPainter({required this.sparks, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    for (final _GoldSpark s in sparks) {
      final double dy = (s.y + progress * s.speed) % 1.0;
      final double dx = (s.x + math.sin((progress * 2 * math.pi) + s.y * 6) * 0.015) % 1.0;
      paint.color = NewYear2027Service.champagneGold.withValues(alpha: s.opacity);
      canvas.drawCircle(Offset(dx * size.width, dy * size.height), s.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GoldStarfieldPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
