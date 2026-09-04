import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:zero_smoke/core/providers/haptic_provider.dart';
import 'package:zero_smoke/core/widgets/custom_error_boundary.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/focus_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/theme_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/precision_ticker.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/widgets/shimmer_loading.dart';
import 'package:zero_smoke/core/widgets/custom_app_bar.dart';
import 'package:zero_smoke/core/widgets/dynamic_background_wrapper.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/dashboard_layout_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/dashboard_extra_cards.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../domain/motivation_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  StreamSubscription? _accelerometerSubscription;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _initFocusSensor();
    _playMasterWelcomeHaptic();
  }

  void _playMasterWelcomeHaptic() async {
    final isMaster = ref.read(isMasterThemeEnabledProvider);
    if (isMaster) {
      ref.read(hapticProvider).success();
    }
  }

  void _initFocusSensor() {
    _accelerometerSubscription = accelerometerEvents.listen((event) {
      if (!mounted) return;
      final bool isFaceDown = event.z < -8.5;
      if (ref.read(isFocusModeProvider) != isFaceDown) {
        ref.read(isFocusModeProvider.notifier).state = isFaceDown;
        if (isFaceDown) {
          HapticFeedback.vibrate();
        }
      }
    });
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    _scrollController.dispose();
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  Future<void> _pickCustomAudio() async {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Ses seçme özelliği için 'file_picker' paketi gereklidir.")),
    );
  }

  void _checkMilestones(int notSmokedCount) {
    if (notSmokedCount == 10 || notSmokedCount == 20) {
      ref.read(milestonePulseProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final layoutSettings = ref.watch(dashboardLayoutProvider);
    final isFocusMode = ref.watch(isFocusModeProvider);
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    
    if (isFocusMode) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            const BreathingCircle(),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: TextButton.icon(
                  onPressed: _pickCustomAudio,
                  icon: const Icon(Icons.music_note_rounded, color: Colors.cyanAccent),
                  label: const Text("Özel Ses Seç", style: TextStyle(color: Colors.cyanAccent)),
                  style: TextButton.styleFrom(backgroundColor: Colors.white10),
                ),
              ),
            ),
          ],
        ),
      );
    }

    ref.listen(quitStatsProvider, (prev, next) {
      if (next.hasValue) {
        _checkMilestones(next.value!.notSmokedCount);
      }
    });

    final layoutNotifier = ref.read(dashboardLayoutProvider.notifier);
    final visibleCardKeys = layoutSettings.cardOrder
        .where((key) => layoutNotifier.isCardVisible(key))
        .toList();

    return metricsAsync.when(
      data: (metrics) {
        return Container(
          color: Colors.transparent,
          child: Stack(
            children: [
              Scaffold(
                backgroundColor: Colors.transparent,
                extendBodyBehindAppBar: true,
                appBar: CustomAppBar(
                  title: l10n.appTitle,
                  showLogo: true,
                  scrollController: _scrollController,
                ),
                body: SafeArea(
                  child: ReorderableListView.builder(
                    scrollController: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
                    proxyDecorator: (Widget child, int index, Animation<double> animation) {
                      return AnimatedBuilder(
                        animation: animation,
                        builder: (BuildContext context, Widget? child) {
                          final double animValue = Curves.easeInOut.transform(animation.value);
                          final double scale = 1.0 + (0.02 * animValue);
                          return Transform.scale(
                            scale: scale,
                            child: Material(
                              color: Colors.transparent,
                              elevation: 8,
                              shadowColor: Colors.black38,
                              borderRadius: BorderRadius.circular(24),
                              child: child,
                            ),
                          );
                        },
                        child: child,
                      );
                    },
                    onReorder: (int oldIndex, int newIndex) {
                      HapticFeedback.mediumImpact();
                      ref.read(dashboardLayoutProvider.notifier).reorderVisibleCards(oldIndex, newIndex);
                    },
                    itemCount: visibleCardKeys.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String cardKey = visibleCardKeys[index];
                      return Padding(
                        key: ValueKey(cardKey),
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildAnimatedItem(
                          index + 1,
                          _buildCardByKey(cardKey, metrics),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => _buildLoadingSkeleton(theme),
      error: (Object e, StackTrace s) => CustomErrorBoundary(
        skeleton: _buildLoadingSkeleton(theme),
        child: const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildLoadingSkeleton(ThemeData theme) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: 10),
          ShimmerLoading(width: double.infinity, height: 200, borderRadius: 24),
          SizedBox(height: 16),
          Center(child: ShimmerLoading(width: 120, height: 32, borderRadius: 30)),
          SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(child: ShimmerLoading(width: double.infinity, height: 100, borderRadius: 24)),
              SizedBox(width: 16),
              Expanded(child: ShimmerLoading(width: double.infinity, height: 100, borderRadius: 24)),
            ],
          ),
          SizedBox(height: 16),
          ShimmerLoading(width: double.infinity, height: 120, borderRadius: 24),
          SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCardByKey(String key, QuitStats metrics) {
    switch (key) {
      case 'motivation':
        return const MotivationPosterWidget();
      case 'willpower':
        return const WillpowerTrackerCard();
      case 'ticker':
        return PrecisionTicker(
          startDate: metrics.startDate,
          totalVolumeSeconds: metrics.totalVolumeDuration.inSeconds - metrics.duration.inSeconds,
        );
      case 'financial':
        return const FinancialSavingsCard();
      case 'cigarettes':
        return const CigarettesNotSmokedCard();
      case 'milestone':
        return const NextMilestoneCard();
      case 'relief':
        return const QuickReliefCard();
      case 'dream_chest':
        return const DreamChestPreviewCard();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final double start = 0.1 + (index * 0.08);
        final double end = start + 0.4;
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0), curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - curve.value)),
            child: child,
          ),
        );
      },
    );
  }
}

class MotivationPosterWidget extends StatefulWidget {
  const MotivationPosterWidget({super.key});

  @override
  State<MotivationPosterWidget> createState() => _MotivationPosterWidgetState();
}

class _MotivationPosterWidgetState extends State<MotivationPosterWidget> with TickerProviderStateMixin {
  late List<MotivationItem> _items;
  int _currentIndex = 0;
  int _currentFontIndex = 0;
  int _currentColorIndex = 0;

  late AnimationController _controller;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<TextStyle Function({double? fontSize, FontWeight? fontWeight, Color? color, double? height, double? letterSpacing, List<Shadow>? shadows})> _fontStyles = [
    GoogleFonts.plusJakartaSans,
    GoogleFonts.outfit,
    GoogleFonts.montserrat,
    GoogleFonts.spaceGrotesk,
    GoogleFonts.playfairDisplay,
    GoogleFonts.poppins,
    GoogleFonts.cinzel,
  ];

  final List<Color> _accentColors = [
    const Color(0xFF69F0AE), // Neon Green
    const Color(0xFF00E5FF), // Cyan Accent
    const Color(0xFFFFD700), // Gold
    const Color(0xFFFF4081), // Pink Accent
    const Color(0xFFB388FF), // Purple Accent
    const Color(0xFFFFAB40), // Orange Accent
  ];

  @override
  void initState() {
    super.initState();
    _items = MotivationService.getAllItems();
    if (_items.isNotEmpty) {
      _currentIndex = Random().nextInt(_items.length);
      _currentFontIndex = Random().nextInt(_fontStyles.length);
      _currentColorIndex = Random().nextInt(_accentColors.length);
    }
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _cycleQuote() {
    HapticFeedback.lightImpact();
    _controller.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _items.length;
        _currentFontIndex = Random().nextInt(_fontStyles.length);
        _currentColorIndex = (_currentColorIndex + 1) % _accentColors.length;
      });
      _controller.forward();
    });
  }

  Widget _buildHighlightedText(String text, BuildContext context, Color accentColor) {
    const List<String> highlightKeywords = [
      'özgür', 'nefes', 'renk', 'renkler', 'güç', 'irade', 'başarı', 'temiz',
      'yaşam', 'zafer', 'ışık', 'mutluluk', 'temel', 'gelecek', 'adım', 'değişim',
      'duman', 'hiç', 'asla', 'bugün', 'yarın', 'karar', 'disiplin', 'zihin', 'beden',
      'negatif', 'pozitif', 'gölge', 'güneş', 'öz', 'özgürlük'
    ];

    final fontBuilder = _fontStyles[_currentFontIndex];

    final words = text.split(' ');
    final spans = <TextSpan>[];

    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      final cleanWord = word.replaceAll(RegExp(r'[^\w\s]'), '').toLowerCase();
      final bool isKeyword = highlightKeywords.contains(cleanWord) || (word == word.toUpperCase() && word.length > 3);

      spans.add(
        TextSpan(
          text: "$word ",
          style: fontBuilder(
            fontSize: isKeyword ? 18 : 15,
            fontWeight: isKeyword ? FontWeight.w900 : FontWeight.w600,
            color: isKeyword ? accentColor : Colors.white,
            height: 1.35,
            letterSpacing: 0.3,
            shadows: const [
              Shadow(
                color: Colors.black54,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      );
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final currentItem = _items[_currentIndex];
    final rawColor = _accentColors[_currentColorIndex];

    final bgScope = DynamicBackgroundScope.of(context);
    final bool isBgLight = bgScope?.isLight ?? (DateTime.now().hour >= 6 && DateTime.now().hour < 18);

    final Color currentColor = isBgLight
        ? HSLColor.fromColor(rawColor).withLightness(0.35).withSaturation(0.95).toColor()
        : rawColor;

    return GestureDetector(
      onTap: _cycleQuote,
      onLongPress: () {
        HapticFeedback.mediumImpact();
        Clipboard.setData(ClipboardData(text: currentItem.content));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Motivasyon sözü panoya kopyalandı!"),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: FadeTransition(
        opacity: _controller,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isBgLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isBgLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.15),
                  width: 0.8,
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 4,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            currentColor,
                            currentColor.withOpacity(isBgLight ? 0.6 : 0.3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: currentColor.withOpacity(isBgLight ? 0.7 : 0.8),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                          BoxShadow(
                            color: isBgLight ? Colors.white.withOpacity(0.8) : Colors.black.withOpacity(0.5),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildHighlightedText(currentItem.content, context, currentColor),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              ScaleTransition(
                                scale: _pulseAnimation,
                                child: Icon(
                                  Icons.touch_app_rounded,
                                  size: 14,
                                  color: currentColor.withOpacity(isBgLight ? 0.9 : 0.8),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Dokunarak değiştir",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: (isBgLight ? Colors.black87 : Colors.white70).withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
