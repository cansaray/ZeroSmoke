import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:zero_smoke/core/services/wallpaper_service.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/settings/presentation/providers/wallpaper_settings_provider.dart';
import 'package:zero_smoke/features/wallpaper/domain/models/wallpaper_template.dart';
import 'package:zero_smoke/features/wallpaper/providers/wallpaper_provider.dart';

/// A screen that provides a studio environment for generating and previewing procedural wallpapers.
class WallpaperStudioScreen extends ConsumerStatefulWidget {
  const WallpaperStudioScreen({super.key});

  @override
  ConsumerState<WallpaperStudioScreen> createState() => _WallpaperStudioScreenState();
}

class _WallpaperStudioScreenState extends ConsumerState<WallpaperStudioScreen> {
  bool _isApplying = false;
  
  // Parallax state
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  double _offsetX = 0.0;
  double _offsetY = 0.0;

  @override
  void initState() {
    super.initState();
    _initParallax();
    // Use existing preview if available, otherwise generate new
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(wallpaperPreviewProvider).bytes == null) {
        _generateNew();
      }
    });
  }

  void _initParallax() {
    _gyroscopeSubscription = gyroscopeEventStream().listen((GyroscopeEvent event) {
      if (!mounted) return;
      setState(() {
        // We use event.y for horizontal (X) and event.x for vertical (Y) parallax
        // Values are integrated with a damping factor and clamped for subtle effect
        _offsetX = (_offsetX + event.y * 1.5).clamp(-12.0, 12.0);
        _offsetY = (_offsetY + event.x * 1.5).clamp(-12.0, 12.0);
        
        // Soft return to center
        _offsetX *= 0.95;
        _offsetY *= 0.95;
      });
    });
  }

  @override
  void dispose() {
    _gyroscopeSubscription?.cancel();
    super.dispose();
  }

  Future<void> _generateNew() async {
    HapticFeedback.selectionClick();
    try {
      await ref.read(wallpaperPreviewProvider.notifier).generateNew();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Generation failed: $e')),
        );
      }
    }
  }

  Future<void> _applyWallpaper() async {
    final WallpaperPreviewState preview = ref.read(wallpaperPreviewProvider);
    final WallpaperSettings settings = ref.read(wallpaperSettingsProvider);
    if (preview.bytes == null || _isApplying) return;

    setState(() {
      _isApplying = true;
    });

    try {
      final bool success = await WallpaperService.setWallpaper(
        preview.bytes!,
        applyToLockScreen: settings.applyToLockScreen,
        applyToHomeScreen: settings.applyToHomeScreen,
      );
      
      if (mounted) {
        String message;
        if (!settings.applyToLockScreen && !settings.applyToHomeScreen) {
          message = 'Saved to App Visual State (In-App Only)';
        } else {
          message = success ? 'Wallpaper Applied Successfully!' : 'Failed to apply wallpaper';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isApplying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final WallpaperPreviewState preview = ref.watch(wallpaperPreviewProvider);
    final bool isGenerating = preview.isGenerating;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: <Widget>[
          // High-Res Preview Area
          Center(
            child: Transform.translate(
              offset: Offset(_offsetX, _offsetY),
              child: preview.bytes != null
                  ? Container(
                      decoration: BoxDecoration(
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.05),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: AspectRatio(
                        aspectRatio: 1080 / 2400,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.memory(
                            preview.bytes!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    )
                  : const CircularProgressIndicator(color: Colors.white),
            ),
          ),

          // Loading Overlay
          if (isGenerating || _isApplying)
            Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const CircularProgressIndicator(
                      color: Colors.greenAccent,
                      strokeWidth: 2,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isGenerating ? "ORCHESTRATING PIXELS..." : "APPLYING TO SYSTEM...",
                      style: GoogleFonts.jetBrainsMono(
                        color: Colors.white70,
                        letterSpacing: 4,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Action Overlay
          SafeArea(
            child: Transform.translate(
              offset: Offset(-_offsetX * 1.5, -_offsetY * 1.5), // Inverse for 3D depth feel
              child: Column(
                children: <Widget>[
                  _buildAppBar(),
                  const Spacer(),
                  _buildTemplateSelector(),
                  _buildBottomActions(preview),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Column(
            children: <Widget>[
              Text(
                "WALLPAPER ENGINE",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 2,
                ),
              ),
              Text(
                "PROCEDURAL GEN V2.0",
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.greenAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildTemplateSelector() {
    final AsyncValue<QuitStats> quitStats = ref.watch(quitStatsProvider);
    final int selectedIndex = ref.watch(wallpaperPreviewProvider).selectedTemplateIndex;

    return quitStats.when(
      data: (QuitStats stats) {
        final int volumeDays = stats.volumeDays;

        return Container(
          height: 100,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: WallpaperTemplate.all.length,
            itemBuilder: (BuildContext context, int index) {
              final WallpaperTemplate template = WallpaperTemplate.all[index];
              final bool isLocked = volumeDays < template.requiredDays;
              final bool isSelected = selectedIndex == template.id;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () {
                    if (isLocked) {
                      HapticFeedback.vibrate();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Unlocks at Day ${template.requiredDays} Smoke-Free"),
                          backgroundColor: Colors.orangeAccent,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    } else {
                      ref.read(wallpaperPreviewProvider.notifier).selectTemplate(template.id);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 140,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.greenAccent.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? Colors.greenAccent : Colors.white10,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                template.name,
                                style: GoogleFonts.inter(
                                  color: isLocked ? Colors.white30 : Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isLocked ? "DAY ${template.requiredDays} UNLOCK" : "UNLOCKED",
                                style: GoogleFonts.jetBrainsMono(
                                  color: isLocked ? Colors.orangeAccent : Colors.greenAccent,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isLocked)
                          const Positioned(
                            top: 8,
                            right: 8,
                            child: Icon(Icons.lock_outline, color: Colors.orangeAccent, size: 14),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(height: 100),
      error: (_, __) => const SizedBox(height: 100),
    );
  }

  Widget _buildBottomActions(WallpaperPreviewState preview) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.transparent, Colors.black.withValues(alpha: 0.8)],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (preview.quote != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                preview.quote!,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          Row(
            children: <Widget>[
              Expanded(
                child: _ActionButton(
                  onPressed: _generateNew,
                  icon: Icons.auto_awesome,
                  label: "RE-ROLL",
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _ActionButton(
                  onPressed: _applyWallpaper,
                  icon: Icons.wallpaper_rounded,
                  label: "APPLY",
                  color: Colors.greenAccent.shade700,
                  isPrimary: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final Color color;
  final bool isPrimary;

  const _ActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            border: isPrimary ? null : Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
