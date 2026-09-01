import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';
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
  double _scrollOffset = 0.0;
  double _parallaxOffset = 0.0;
  StreamSubscription? _accelerometerSubscription;
  late final Timer _imageTimer;
  int _currentImageIndex = 0;

  final List<String> _headerImages = [
    "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?q=80&w=1920&auto=format&fit=crop", // Mountain
    "https://images.unsplash.com/photo-1501854140801-50d01698950b?q=80&w=1920&auto=format&fit=crop", // Nature
    "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?q=80&w=1920&auto=format&fit=crop", // Forest
    "https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=1920&auto=format&fit=crop", // Landscape
  ];

  @override
  void initState() {
    super.initState();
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

    _imageTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() {
          _currentImageIndex = (_currentImageIndex + 1) % _headerImages.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _imageTimer.cancel();
    _appearanceController.dispose();
    _accelerometerSubscription?.cancel();
    super.dispose();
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

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.3),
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
              
              return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification) {
                    setState(() {
                      _scrollOffset = notification.metrics.pixels;
                    });
                  }
                  // Haptic feedback at scroll edges
                  if (notification is ScrollEndNotification) {
                    if (notification.metrics.atEdge) {
                      HapticFeedback.lightImpact();
                    }
                  }
                  return true;
                },
                child: ScrollOffsetProvider(
                  scrollOffset: _scrollOffset,
                  child: ListView.builder(
                    key: const PageStorageKey('health_gains_list'),
                    padding: const EdgeInsets.fromLTRB(20, 230, 20, 140),
                    physics: const BouncingScrollPhysics(),
                    itemCount: milestones.length,
                    itemBuilder: (BuildContext context, int index) {
                      final HealthMilestone milestone = milestones[index];
                      final double progress = progressValues[index];
                      
                      return _buildAnimatedItem(
                        index, 
                        HealthMilestoneCard(
                          milestone: milestone,
                          progress: progress,
                          onTap: () => _showMilestoneDetails(milestone, progress, theme),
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

          // Pinned Image (Zirve Resmi) - Header Image
          Positioned(
            top: kToolbarHeight + 15, // CustomAppBar height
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
                  child: Stack(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(seconds: 2),
                        child: Image.network(
                          _headerImages[_currentImageIndex],
                          key: ValueKey<int>(_currentImageIndex),
                          width: double.infinity,
                          height: 140,
                          fit: BoxFit.cover,
                          color: Colors.black.withOpacity(0.2),
                          colorBlendMode: BlendMode.darken,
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
                ),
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
