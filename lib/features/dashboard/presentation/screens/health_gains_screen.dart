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
import '../../../../core/performance/performance_provider.dart';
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
  late final int _randomHeaderIndex;
  late final bool _showQuoteHeader;

  final List<String> _headerImages = [
    "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?q=80&w=1920&auto=format&fit=crop", // Mountain
    "https://images.unsplash.com/photo-1501854140801-50d01698950b?q=80&w=1920&auto=format&fit=crop", // Nature
    "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?q=80&w=1920&auto=format&fit=crop", // Forest
    "https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=1920&auto=format&fit=crop", // Landscape
  ];

  final List<Map<String, dynamic>> _motivationalQuotes = [
    {
      "text": "HER NEFES BİR BAŞLANGIÇTIR",
      "color": const Color(0xFF1E3A8A),
      "accent": Colors.cyanAccent,
    },
    {
      "text": "DOĞA SİZE TEŞEKKÜR EDİYOR",
      "color": const Color(0xFF064E3B),
      "accent": Colors.greenAccent,
    },
    {
      "text": "ZİNCİRLERİ KIR, ÖZGÜR OL",
      "color": const Color(0xFF450A0A),
      "accent": Colors.orangeAccent,
    },
    {
      "text": "YENİ BİR SEN İNŞA EDİLİYOR",
      "color": const Color(0xFF312E81),
      "accent": Colors.indigoAccent,
    },
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    final random = math.Random();
    _showQuoteHeader = random.nextBool();
    _randomHeaderIndex = random.nextInt(_showQuoteHeader ? _motivationalQuotes.length : _headerImages.length);

    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      if (!mounted) return;
      setState(() {
        _parallaxOffset = (event.x * 3).clamp(-15.0, 15.0);
      });
    });
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    _scrollController.dispose();
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  Color _getTimeBasedFilter() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 8) return Colors.orange.withOpacity(0.2); // Gün doğumu
    if (hour >= 18 && hour < 21) return Colors.deepOrange.withOpacity(0.2); // Gün batımı
    if (hour >= 21 || hour < 5) return Colors.indigo.withOpacity(0.3); // Gece
    return Colors.transparent; // Gündüz
  }

  double _getAdaptiveBlur() {
    final hour = DateTime.now().hour;
    if (hour >= 20 || hour < 6) return 15.0;
    if (hour >= 18 || hour < 20) return 12.0;
    return 8.0;
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final perfState = ref.watch(performanceProvider);
    final double adaptiveBlur = _getAdaptiveBlur() * perfState.blurFactor;

    // Dynamic background based on header type
    final Color dynamicBg = _showQuoteHeader 
        ? (_motivationalQuotes[_randomHeaderIndex]["color"] as Color).withOpacity(0.15)
        : Colors.black.withOpacity(0.3);

    return Scaffold(
      backgroundColor: dynamicBg,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: adaptiveBlur, sigmaY: adaptiveBlur),
              child: Container(color: Colors.transparent),
            ),
          ),
          metricsAsync.when(
            data: (QuitStats metrics) {
              final List<double> progressValues = milestones.map((m) => m.getProgress(metrics.duration)).toList();
              
              // Find the index with highest progress < 100% (The "Focus" milestone)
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

              // Normal order: Just the list of indices
              final List<int> sortedIndices = List.generate(milestones.length, (i) => i);
              
              // We want to scroll past completed items
              int completedCount = 0;
              for (final p in progressValues) {
                if (p >= 1.0) completedCount++;
              }

              // Auto-scroll logic: only on first load
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_scrollController.hasClients && _scrollOffset == 0 && completedCount > 0) {
                  // Approximate height of a closed card is ~80-100 units
                  // We jump to just before the focus item or the first non-completed item
                  final double jumpOffset = (completedCount * 105.0).clamp(0.0, _scrollController.position.maxScrollExtent);
                  _scrollController.jumpTo(jumpOffset);
                }
              });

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
                    padding: const EdgeInsets.fromLTRB(20, 230, 20, 140),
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
              padding: const EdgeInsets.fromLTRB(20, 230, 20, 140),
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
            height: 140,
            child: Transform.translate(
              offset: Offset(_parallaxOffset, 0),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  child: _showQuoteHeader ? _buildQuotePoster() : _buildImageHeader(),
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

  Widget _buildImageHeader() {
    return Stack(
      children: [
        Image.network(
          _headerImages[_randomHeaderIndex],
          width: double.infinity,
          height: 140,
          fit: BoxFit.cover,
        ),
        Positioned.fill(
          child: Container(
            color: _getTimeBasedFilter(),
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.4),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuotePoster() {
    final quote = _motivationalQuotes[_randomHeaderIndex];
    return Container(
      width: double.infinity,
      height: 140,
      decoration: BoxDecoration(
        color: quote["color"] as Color,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (quote["color"] as Color),
            (quote["color"] as Color).withOpacity(0.8),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: CustomPaint(
                painter: PosterPatternPainter(accent: quote["accent"] as Color),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                quote["text"] as String,
                textAlign: TextAlign.center,
                style: GoogleFonts.bebasNeue(
                  fontSize: 28,
                  letterSpacing: 2,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: (quote["accent"] as Color).withOpacity(0.5),
                      blurRadius: 10,
                      offset: Offset(_parallaxOffset * 0.5, 2),
                    ),
                    Shadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 15,
                      offset: Offset(_parallaxOffset, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
                color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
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
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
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

class PosterPatternPainter extends CustomPainter {
  final Color accent;
  PosterPatternPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accent
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < size.width; i += 20) {
      canvas.drawLine(Offset(i.toDouble(), 0), Offset(i.toDouble(), size.height), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
