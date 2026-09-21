import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../domain/models/achievement_model.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "ŞAMPİYONLAR ODASI",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 1.5,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          tooltip: "Geri Dön",
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: statsAsync.when(
        data: (QuitStats stats) {
          final List<Achievement> unlocked = allAchievements.where((Achievement a) => a.isUnlocked(stats.days)).toList();
          final List<Achievement> locked = allAchievements.where((Achievement a) => !a.isUnlocked(stats.days)).toList();

          return Column(
            children: <Widget>[
              // 1. ÜST KATMAN: Kazanılan Madalyalar & Podyum (Geniş Esnek Alan - Floating UI & Yüksek Hacim)
              Expanded(
                child: UnlockedPodiumSection(unlockedMedals: unlocked, stats: stats),
              ),

              // 2. ALT KATMAN: Kompakt Kilitli Hedefler Barı (Sabit ve Zarif ~120px)
              SizedBox(
                height: 120,
                child: LockedTargetsSection(lockedMedals: locked, currentDays: stats.days),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Colors.cyanAccent),
        ),
        error: (Object e, StackTrace s) => Center(
          child: Text("Hata: $e", style: const TextStyle(color: Colors.redAccent)),
        ),
      ),
    );
  }
}

/// 1. Üst Katman: Sayfalanabilir Büyük Madalyalar, Neon Podyum ve Sıfır Zemin (Floating UI)
class UnlockedPodiumSection extends StatefulWidget {
  final List<Achievement> unlockedMedals;
  final QuitStats stats;

  const UnlockedPodiumSection({
    super.key,
    required this.unlockedMedals,
    required this.stats,
  });

  @override
  State<UnlockedPodiumSection> createState() => _UnlockedPodiumSectionState();
}

class _UnlockedPodiumSectionState extends State<UnlockedPodiumSection> {
  late final PageController _pageController;
  double _currentPageValue = 0.0;

  @override
  void initState() {
    super.initState();
    //viewportFraction artırılarak orta madalyanın hacmi ve ihtişamı büyütüldü
    _pageController = PageController(viewportFraction: 0.70);
    _pageController.addListener(() {
      setState(() {
        _currentPageValue = _pageController.page ?? 0.0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.unlockedMedals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            "Henüz madalya kazanılmadı.\nİlk 24 saati atlattığında Şampiyonlar Odası aktifleşecek!",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(color: Colors.white54, fontSize: 13, height: 1.5),
          ),
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      itemCount: widget.unlockedMedals.length,
      itemBuilder: (BuildContext context, int index) {
        final Achievement achievement = widget.unlockedMedals[index];
        final double distance = (_currentPageValue - index).abs();
        final double scale = (1.0 - (distance * 0.25)).clamp(0.75, 1.0);
        final double opacity = (1.0 - (distance * 0.4)).clamp(0.5, 1.0);

        return Center(
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      opaque: false,
                      pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
                          InteractiveMedal3DView(
                        achievement: achievement,
                        assetPath: achievement.assetPath,
                      ),
                    ),
                  );
                },
                child: Hero(
                  tag: 'medal_${achievement.id}',
                  child: SizedBox(
                    width: 280,
                    height: 400,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        // 1. Zemin Katman (Arka Plan Dairesi)
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.cyanAccent.withValues(alpha: 0.10),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.cyanAccent.withValues(alpha: 0.20),
                                blurRadius: 100,
                                spreadRadius: 50,
                              ),
                            ],
                          ),
                        ),

                        // 2. Spot Işıklar (4 Yönlü Aydınlatma)
                        Positioned(top: 40, left: 20, child: _buildSpotlight()),
                        Positioned(top: 40, right: 20, child: _buildSpotlight()),
                        Positioned(bottom: 120, left: 20, child: _buildSpotlight()),
                        Positioned(bottom: 120, right: 20, child: _buildSpotlight()),

                        // 3. & 4. Madalya, Podyum ve Başlık
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Madalya (Şampiyon)
                            Image.asset(
                              achievement.assetPath,
                              width: 230,
                              height: 230,
                              fit: BoxFit.contain,
                            ),
                            // 3D Podyum (Stand)
                            Transform.translate(
                              offset: const Offset(0, -12), // Madalyaya tam oturması için yukarı kaydırma
                              child: Container(
                                width: 140,
                                height: 18,
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.all(Radius.elliptical(140, 18)),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[Color(0xFF424242), Colors.black],
                                  ),
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(
                                      color: Colors.black,
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              achievement.title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.rajdhani(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.3,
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
          ),
        );
      },
    );
  }

  Widget _buildSpotlight() {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[
            Colors.lightBlueAccent.withValues(alpha: 0.15),
            Colors.transparent,
          ],
          stops: const <double>[0.1, 1.0],
        ),
      ),
    );
  }
}

/// 2. Merkez Etkileşimi: 3D Flip ve Hero Animasyonlu Detay Ekranı
class InteractiveMedal3DView extends StatefulWidget {
  final Achievement achievement;
  final String assetPath;
  final String username;

  const InteractiveMedal3DView({
    super.key,
    required this.achievement,
    required this.assetPath,
    this.username = "Kadir",
  });

  @override
  State<InteractiveMedal3DView> createState() => _InteractiveMedal3DViewState();
}

class _InteractiveMedal3DViewState extends State<InteractiveMedal3DView> {
  double _angleY = 0.0;
  double _dragStartX = 0.0;

  @override
  Widget build(BuildContext context) {
    final bool isBackVisible = ((_angleY.abs() % (2 * math.pi)) > (math.pi / 2)) &&
        ((_angleY.abs() % (2 * math.pi)) < (3 * math.pi / 2));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: <Widget>[
          // Backdrop Filter Blur
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(color: Colors.black.withValues(alpha: 0.75)),
          ),

          // Close Button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          // Center 3D Interactive Card
          Center(
            child: GestureDetector(
              onPanStart: (DragStartDetails details) {
                _dragStartX = details.globalPosition.dx;
              },
              onPanUpdate: (DragUpdateDetails details) {
                setState(() {
                  _angleY += (details.globalPosition.dx - _dragStartX) * 0.015;
                  _dragStartX = details.globalPosition.dx;
                });
              },
              child: Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(_angleY),
                alignment: Alignment.center,
                child: SizedBox(
                  width: 300,
                  height: 440,
                  child: isBackVisible
                      ? Transform(
                          transform: Matrix4.identity()..rotateY(math.pi),
                          alignment: Alignment.center,
                          child: _buildBackCard(),
                        )
                      : _buildFrontCard(),
                ),
              ),
            ),
          ),

          // Bottom Hint
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "3D çevirmek için sağa/sola sürükleyin",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.5), width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.cyanAccent.withValues(alpha: 0.25),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Hero(
            tag: 'medal_${widget.achievement.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                widget.assetPath,
                width: 220,
                height: 220,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            widget.achievement.title.toUpperCase(),
            style: GoogleFonts.rajdhani(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Hedef: ${widget.achievement.requiredDays} Gün",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.cyanAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF1F242D), Color(0xFF0D1117)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.5), width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.amberAccent.withValues(alpha: 0.2),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.military_tech_rounded, color: Colors.amberAccent, size: 28),
              const SizedBox(width: 12),
              Text(
                "ŞAMPİYON DOSYASI",
                style: GoogleFonts.rajdhani(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.amberAccent,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 32),
          _infoRow("Şampiyon:", widget.username),
          const SizedBox(height: 12),
          _infoRow("Gereksinim:", "${widget.achievement.requiredDays} Gün"),
          const SizedBox(height: 12),
          _infoRow("Rütbe:", widget.achievement.tier.name.toUpperCase()),
          const SizedBox(height: 24),
          Text(
            "AÇIKLAMA / LORE:",
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              color: Colors.white54,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.achievement.description,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white60, fontSize: 13)),
        Text(value, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

/// 3. Alt Katman: Kompakt Kilitli Hedefler Barı (Max 120px, Mini Hap / Pill Kartları)
class LockedTargetsSection extends StatelessWidget {
  final List<Achievement> lockedMedals;
  final int currentDays;

  const LockedTargetsSection({
    super.key,
    required this.lockedMedals,
    required this.currentDays,
  });

  static const ColorFilter _grayscaleFilter = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0,      0,      0,      1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF0B0E12),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  "KİLİTLİ HEDEFLER",
                  style: GoogleFonts.rajdhani(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white60,
                    letterSpacing: 1.1,
                  ),
                ),
                Text(
                  "${lockedMedals.length} Hedef",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: Colors.white38,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: lockedMedals.isEmpty
                ? Center(
                    child: Text(
                      "Tüm madalyalar açıldı!",
                      style: GoogleFonts.plusJakartaSans(color: Colors.cyanAccent, fontSize: 11),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: lockedMedals.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Achievement achievement = lockedMedals[index];
                      final int daysLeft = (achievement.requiredDays - currentDays).clamp(1, 99999);

                      return Container(
                        width: 140,
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF13161C),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Row(
                          children: <Widget>[
                            // Küçük Grayscale Thumbnail
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 42,
                                height: 42,
                                child: ColorFiltered(
                                  colorFilter: _grayscaleFilter,
                                  child: Opacity(
                                    opacity: 0.25,
                                    child: Image.asset(
                                      achievement.assetPath,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Detaylar (Kilit, Başlık, Gün)
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    achievement.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: <Widget>[
                                      const Icon(Icons.lock_outline_rounded, size: 10, color: Colors.orangeAccent),
                                      const SizedBox(width: 3),
                                      Text(
                                        "$daysLeft Gün",
                                        style: GoogleFonts.jetBrainsMono(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w300,
                                          color: Colors.orangeAccent,
                                        ),
                                      ),
                                    ],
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
        ],
      ),
    );
  }
}
