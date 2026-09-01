import 'dart:convert';
import 'dart:async';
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
import 'package:zero_smoke/features/sharing/presentation/widgets/share_story_widget.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/widgets/shimmer_loading.dart';
import 'package:zero_smoke/core/widgets/custom_app_bar.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  String? _dailyQuote;
  StreamSubscription? _accelerometerSubscription;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _loadDailyQuote();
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
      // Face down usually means Z is negative (around -9.8)
      final bool isFaceDown = event.z < -8.5;
      if (ref.read(isFocusModeProvider) != isFaceDown) {
        ref.read(isFocusModeProvider.notifier).state = isFaceDown;
        if (isFaceDown) {
          HapticFeedback.vibrate();
        }
      }
    });
  }

  Future<void> _loadDailyQuote() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/quotes.json');
      final List<dynamic> quotes = jsonDecode(jsonString);
      if (quotes.isNotEmpty) {
        // 365 gün için farklı söz seçimi logic'i
        final int dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
        final int index = dayOfYear % quotes.length;
        
        if (!mounted) return;
        final String languageCode = Localizations.localeOf(context).languageCode;
        setState(() {
          _dailyQuote = quotes[index][languageCode] ?? quotes[index]['en'];
        });
      }
    } catch (e) {
      debugPrint("Quote load error: $e");
    }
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

  Color _getProgressionColor(int notSmokedCount, bool isMaster) {
    if (isMaster) return const Color(0xFF1A1A0D); // Deep Goldish Black
    
    // Adaptive Lighting: Günün saatine ve sigara sayısına göre parlaklık
    final hour = DateTime.now().hour;
    final isNight = hour >= 21 || hour < 6;
    
    final double intensity = (notSmokedCount / 100).clamp(0.0, 1.0);
    final baseColor = isNight ? Colors.black : const Color(0xFF0D1F1F);
    final targetColor = isNight ? const Color(0xFF1A3A3A) : const Color(0xFF2A5A5A);

    return Color.lerp(baseColor, targetColor, intensity)!;
  }

  void _checkMilestones(int notSmokedCount) {
    if (notSmokedCount == 10 || notSmokedCount == 20) {
      ref.read(milestonePulseProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final isFocusMode = ref.watch(isFocusModeProvider);
    final isMasterTheme = ref.watch(isMasterThemeEnabledProvider);
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    
    if (isFocusMode) {
      return Scaffold(
        backgroundColor: Colors.black,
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

    return metricsAsync.when(
      data: (metrics) {
        final Color bgColor = _getProgressionColor(metrics.notSmokedCount, isMasterTheme);
        
        return Container(
          color: bgColor,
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
                  child: Stack(
                    children: <Widget>[
                      SingleChildScrollView(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SizedBox(height: 10),
                            _buildAnimatedItem(1, 
                              PrecisionTicker(
                                startDate: metrics.startDate,
                                totalVolumeSeconds: metrics.totalVolumeDuration.inSeconds - metrics.duration.inSeconds,
                              ),
                            ),
                            if (_dailyQuote != null) ...[
                              const SizedBox(height: 16),
                              _buildAnimatedItem(2, _buildQuoteCard(metrics)),
                            ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ],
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

  Widget _buildQuoteCard(QuitStats metrics) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              Icon(Icons.format_quote_rounded, color: Colors.amberAccent.withOpacity(0.5), size: 32),
              const SizedBox(height: 12),
              Text(
                _dailyQuote!,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: IconButton(
              icon: const Icon(Icons.share_rounded, color: Colors.white54, size: 20),
              onPressed: () {
                HapticFeedback.mediumImpact();
                _showShareDialog(metrics);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showShareDialog(QuitStats metrics) {
    String selectedUrl = ShareBackgroundPicker.backgrounds["Dağ"]!;
    
    // Format life regained for display
    String lifeStr;
    if (metrics.lifeRegainedMinutes >= 1440) {
      lifeStr = "${(metrics.lifeRegainedMinutes / 1440).toStringAsFixed(1)} Gün";
    } else if (metrics.lifeRegainedMinutes >= 60) {
      lifeStr = "${(metrics.lifeRegainedMinutes / 60).toStringAsFixed(1)} Saat";
    } else {
      lifeStr = "${metrics.lifeRegainedMinutes.toInt()} Dakika";
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShareStoryWidget(
                quote: _dailyQuote!, 
                backgroundUrl: selectedUrl,
                lifeRegained: lifeStr,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    ShareBackgroundPicker(
                      currentUrl: selectedUrl,
                      onSelected: (url) {
                        setDialogState(() => selectedUrl = url);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("İptal", style: TextStyle(color: Colors.white70)),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            // In real app: save to gallery or share via social
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Paylaşım hazır!")),
                            );
                          },
                          icon: const Icon(Icons.share),
                          label: const Text("Paylaş"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amberAccent,
                            foregroundColor: Colors.black,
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


