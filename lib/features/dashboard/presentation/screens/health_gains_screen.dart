import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/stats_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../models/health_milestone.dart';
import 'package:flutter/services.dart';
import '../widgets/health_milestone_card.dart';
import '../../../../core/widgets/shimmer_widget.dart';

class ScrollOffsetProvider extends InheritedWidget {
  final double scrollOffset;
  const ScrollOffsetProvider({
    super.key,
    required this.scrollOffset,
    required super.child,
  });

  static double of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ScrollOffsetProvider>()?.scrollOffset ?? 0.0;
  }

  @override
  bool updateShouldNotify(ScrollOffsetProvider oldWidget) => scrollOffset != oldWidget.scrollOffset;
}

class HealthGainsScreen extends ConsumerStatefulWidget {
  const HealthGainsScreen({super.key});

  @override
  ConsumerState<HealthGainsScreen> createState() => _HealthGainsScreenState();
}

class _HealthGainsScreenState extends ConsumerState<HealthGainsScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  double _scrollOffset = 0.0;
  double _parallaxOffset = 0.0;
  StreamSubscription? _accelerometerSubscription;
  bool _hasScrolledToProgress = false;
  late final int _randomImageIndex;
  late final int _randomQuoteIndex;

  final List<String> _headerImages = [
    "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?q=80&w=1920&auto=format&fit=crop", // Mountain
    "https://images.unsplash.com/photo-1501854140801-50d01698950b?q=80&w=1920&auto=format&fit=crop", // Nature
    "https://images.unsplash.com/photo-1490730141103-6cac27aaab94?q=80&w=1920&auto=format&fit=crop", // Person at sunset
    "https://images.unsplash.com/photo-1491555103944-7c647fd857e6?q=80&w=1920&auto=format&fit=crop", // Person on peak
    "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?q=80&w=1920&auto=format&fit=crop", // Forest
    "https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=1920&auto=format&fit=crop", // Landscape
  ];

  final List<Map<String, dynamic>> _motivationalQuotes = [
    {"text": "DİSİPLİN, CANININ İSTEMEDİĞİ ANLARDA BİLE YAPMAN GEREKENİ YAPABİLME GÜCÜDÜR.", "style": "classic"},
    {"text": "KENDİ SINIRLARINI ZORLAMAYAN BİR ZİHİN, ASLA GERÇEK KAPASİTESİNİ ÖĞRENEMEZ.", "style": "modern"},
    {"text": "HAYATININ KONTROLÜNÜ ELİNE ALMAK İSTİYORSAN, MAZERET ÜRETMEYİ BIRAKMALISIN.", "style": "bold"},
    {"text": "KENDİNE VERDİĞİN SÖZLERİ TUTMAK, ÖZGÜVENİN EN SAĞLAM TEMELİDİR.", "style": "classic"},
    {"text": "ERTELEMEK, GELECEKTEKİ POTANSİYELİNDEN ÇALINMIŞ EN BÜYÜK BORÇTUR.", "style": "modern"},
    {"text": "BİR GÜN DEĞİL, BİRİNCİ GÜN OLSUN; UYGULAYANLAR YAŞAR.", "style": "energetic"},
    {"text": "SİGARAYI BIRAKMAK BİR FEDAKARLIK DEĞİL; ÖZGÜRLÜĞÜNÜ GERİ KAZANMAKTIR.", "style": "classic"},
    {"text": "İÇMEDİĞİN HER AN, İRADENİ ÇELİKLEŞTİRİYOR.", "style": "bold"},
    {"text": "HAYATINI DUMANIN ARKASINA SAKLANARAK DEĞİL, TEMİZ BİR ZİHİNLE YAŞA.", "style": "modern"},
    {"text": "SEN BİR PAKETE BAĞIMLI OLACAK KADAR ZAYIF DEĞİLSİN.", "style": "bold"},
    {"text": "BİR TANEDEN BİR ŞEY OLMAZ CÜMLESİ BAĞIMLILIĞIN EN BÜYÜK TUZAĞIDIR.", "style": "energetic"},
    {"text": "VÜCUDUN SENİN TEK GERÇEK EVİNDİR; ONU BİR TAPINAK GİBİ KORU.", "style": "classic"},
    {"text": "KONTROL EDEBİLDİKLERİNE ODAKLAN, KONTROL EDEMEDİKLERİNİ SERBEST BIRAK.", "style": "modern"},
    {"text": "ZORLUKLAR BİR ENGEL DEĞİL; ÜZERİNDE YÜRÜMEN GEREKEN YOLUN TA KENDİSİDİR.", "style": "bold"},
    {"text": "SİGARAYI BIRAKMAK SADECE SAĞLIK DEĞİL, DEVASA BİR NAKİT AKIŞI DEVRİMİDİR.", "style": "energetic"},
    {"text": "BÜTÇENİ YÖNETEMİYORSAN, HAYATININ HİÇBİR ALANINDA TAM DİSİPLİN SAĞLAYAMAZSIN.", "style": "classic"},
    {"text": "YAPABİLECEĞİNE İNANDIĞIN AN, YOLUN YARISINI ÇOKTAN GEÇMİŞSİNDİR.", "style": "bold"},
    {"text": "ZİRVEYE TIRMANMAK ZORDUR AMA MANZARA SADECE ORADAN MUHTEŞEMDİR.", "style": "classic"},
    {"text": "ASLA PES ETMEYEN BİR İNSANI MAĞLUP ETMEK İMKANSIZDIR.", "style": "bold"},
    {"text": "HER NEFES ALIŞ YENİ BİR ŞANSTIR; O NEFESİ HEDEFLERİNLE DOLDUR.", "style": "energetic"},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    final random = math.Random();
    _randomImageIndex = _headerImages.isEmpty ? 0 : random.nextInt(_headerImages.length);
    _randomQuoteIndex = _motivationalQuotes.isEmpty ? 0 : random.nextInt(_motivationalQuotes.length);

    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    try {
      _accelerometerSubscription = accelerometerEventStream().listen(
        (event) {
          if (!mounted) return;
          setState(() {
            _parallaxOffset = (event.x * 3).clamp(-15.0, 15.0);
          });
        },
        onError: (error) => debugPrint("Accelerometer error: $error"),
      );
    } catch (e) {
      debugPrint("Could not initialize accelerometer: $e");
    }
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    _scrollController.dispose();
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Elite Background: Blurred Atmosphere
          if (_headerImages.isNotEmpty)
            Positioned.fill(
              child: Image.network(
                _headerImages[_randomImageIndex],
                fit: BoxFit.cover,
                color: Colors.black.withOpacity(0.85),
                colorBlendMode: BlendMode.darken,
                errorBuilder: (context, error, stackTrace) => Container(color: Colors.black),
              ),
            ),
          
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(
                color: Colors.transparent,
                child: CustomPaint(
                  painter: NoisePainter(opacity: 0.04),
                ),
              ),
            ),
          ),
          metricsAsync.when(
            data: (QuitStats metrics) {
              final List<double> progressValues = milestones.map((m) => m.getProgress(metrics.duration)).toList();
              
              int focusIndex = -1;
              double maxProgress = -1;
              for (int i = 0; i < progressValues.length; i++) {
                if (progressValues[i] > 0 && progressValues[i] < 1.0) {
                  if (progressValues[i] > maxProgress) {
                    maxProgress = progressValues[i];
                    focusIndex = i;
                  }
                }
              }

              final List<int> sortedIndices = List.generate(milestones.length, (i) => i);
              
              int completedCount = 0;
              for (final p in progressValues) {
                if (p >= 1.0) completedCount++;
              }

              if (!_hasScrolledToProgress) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  if (_scrollController.hasClients && completedCount > 0) {
                    _hasScrolledToProgress = true;
                    final double jumpOffset = (completedCount * 105.0).clamp(0.0, _scrollController.position.maxScrollExtent);
                    _scrollController.jumpTo(jumpOffset);
                  }
                });
              }

              return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification) {
                    setState(() {
                      _scrollOffset = notification.metrics.pixels;
                    });
                  }
                  return true;
                },
                child: ScrollOffsetProvider(
                  scrollOffset: _scrollOffset,
                  child: ListView.builder(
                    controller: _scrollController,
                    key: const PageStorageKey('health_gains_list'),
                    padding: const EdgeInsets.fromLTRB(20, 260, 20, 140), // Increased for taller header
                    physics: const BouncingScrollPhysics(),
                    itemCount: milestones.length,
                    itemBuilder: (BuildContext context, int index) {
                      final int milestoneIndex = sortedIndices[index];
                      final HealthMilestone milestone = milestones[milestoneIndex];
                      final double progress = progressValues[milestoneIndex];
                      final bool isFocus = milestoneIndex == focusIndex;
                      
                      return _buildAnimatedItem(
                        index, 
                        HealthMilestoneCard(
                          key: ValueKey(milestone.title),
                          milestone: milestone,
                          progress: progress,
                          onTap: () => _showMilestoneDetails(milestone, progress, theme),
                          initiallyExpanded: isFocus,
                          isFocus: isFocus,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
            loading: () => ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 260, 20, 140),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ShimmerWidget.rounded(height: 160, borderRadius: 28),
              ),
            ),
            error: (Object e, StackTrace s) => Center(child: Text("Hata: $e", style: TextStyle(color: colorScheme.error))),
          ),

          // Pinned Image (Zirve Resmi) - Header Image or Quote Poster
          Positioned(
            top: kToolbarHeight + 15,
            left: -20,
            right: -20,
            height: 180, // Increased height to cover cards better
            child: Transform.translate(
              offset: Offset(_parallaxOffset, 0),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: ClipRRect(
                  child: _buildCombinedHeader(),
                ),
              ),
            ),
          ),

          // AppBar (Pinned on top of Image)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomAppBar(
              title: "BİYOLOJİK İYİLEŞME",
              titleStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCombinedHeader() {
    if (_motivationalQuotes.isEmpty || _headerImages.isEmpty) return const SizedBox.shrink();
    
    final quote = _motivationalQuotes[_randomQuoteIndex];
    return Stack(
      children: [
        // Background Image
        Image.network(
          _headerImages[_randomImageIndex],
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[900]),
        ),
        // Time-based Filter & Vignette
        Positioned.fill(
          child: _buildTimeBasedVignette(),
        ),
        // Dark Overlay for readability - Opaque at bottom to clip cards
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.6, 1.0],
                colors: [
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.4),
                  Colors.black, // Fully opaque at bottom to consume cards
                ],
              ),
            ),
          ),
        ),
        // Slogan Text with Parallax Shadow and Dynamic Styling
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 0, 30, 30), // Pushed down from topbar, spacing from bottom
            child: Transform.translate(
              offset: Offset(_parallaxOffset * 0.5, 0),
              child: Text(
                quote["text"]?.toString() ?? "",
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.visible,
                style: _getDynamicSloganStyle(quote, _parallaxOffset),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeBasedVignette() {
    final hour = DateTime.now().hour;
    Color vignetteColor;
    if (hour >= 5 && hour < 8) {
      vignetteColor = Colors.orange.withOpacity(0.15); // Morning mist/glow
    } else if (hour >= 18 && hour < 21) {
      vignetteColor = Colors.deepOrange.withOpacity(0.2); // Evening sunset
    } else if (hour >= 21 || hour < 5) {
      vignetteColor = Colors.indigo.withOpacity(0.25); // Night depth
    } else {
      vignetteColor = Colors.transparent;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            vignetteColor,
            Colors.black.withOpacity(0.4),
          ],
        ),
      ),
    );
  }

  TextStyle _getDynamicSloganStyle(Map<String, dynamic> quote, double parallax) {
    final style = quote["style"] as String? ?? "classic";
    
    switch (style) {
      case "modern":
        return GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0.2,
          height: 1.2,
          shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(parallax, 2))],
        );
      case "bold":
        return GoogleFonts.montserrat(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.1,
          shadows: [Shadow(blurRadius: 12, offset: Offset(parallax * 1.2, 4))],
        );
      case "energetic":
        return GoogleFonts.bangers(
          fontSize: 28,
          color: Colors.orangeAccent,
          letterSpacing: 1,
          shadows: [Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 6, offset: Offset(parallax, 3))],
        );
      default:
        return GoogleFonts.bebasNeue(
          fontSize: 26,
          letterSpacing: 1.2,
          color: Colors.white,
          shadows: [
            Shadow(color: Colors.black.withOpacity(0.8), blurRadius: 10, offset: Offset(parallax * 0.8, 4)),
          ],
        );
    }
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final double start = (index * 0.05).clamp(0.0, 0.5);
        final double end = (start + 0.5).clamp(0.0, 1.0);
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start, end, curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - curve.value)),
            child: child,
          ),
        );
      },
    );
  }

  void _showMilestoneDetails(HealthMilestone milestone, double progress, ThemeData theme) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Icon(milestone.icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              milestone.title,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              milestone.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text("ANLADIM", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class NoisePainter extends CustomPainter {
  final double opacity;
  NoisePainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random();
    final paint = Paint();
    for (var i = 0; i < 1500; i++) {
      paint.color = Colors.white.withOpacity(random.nextDouble() * opacity);
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
        0.4,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
