import 'package:flutter/material.dart';
import 'adaptive_color_cache_manager.dart';

/// Custom Material 3 Emphasized / Standard Ease Curve: Cubic(0.4, 0.0, 0.2, 1.0)
const Curve kDiurnalTransitionCurve = Cubic(0.4, 0.0, 0.2, 1.0);

/// Duration for diurnal color lerp transitions
const Duration kDiurnalTransitionDuration = Duration(milliseconds: 800);

/// Manages diurnal background and surface tint shifts using a smooth 800ms lerp.
class DiurnalColorTransitionRunner extends ChangeNotifier {
  final TickerProvider _vsync;
  late final AnimationController _controller;
  late Animation<double> _animation;

  AdaptiveColorPalette _currentPalette;
  AdaptiveColorPalette _targetPalette;
  AdaptiveColorPalette _activePalette;

  DiurnalColorTransitionRunner({
    required TickerProvider vsync,
    required Color initialColor,
  })  : _vsync = vsync,
        _currentPalette = AdaptiveColorCacheManager.instance.getOrCreate(initialColor),
        _targetPalette = AdaptiveColorCacheManager.instance.getOrCreate(initialColor),
        _activePalette = AdaptiveColorCacheManager.instance.getOrCreate(initialColor) {
    _controller = AnimationController(
      vsync: _vsync,
      duration: kDiurnalTransitionDuration,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: kDiurnalTransitionCurve,
    )..addListener(_onAnimationTick);
  }

  /// Current interpolated palette exposing real-time smooth color values.
  AdaptiveColorPalette get palette => _activePalette;

  /// Initiates an 800ms smooth transition to [newBackgroundColor] using Cubic(0.4, 0.0, 0.2, 1.0).
  void transitionTo(Color newBackgroundColor) {
    final AdaptiveColorPalette nextPalette = AdaptiveColorCacheManager.instance.getOrCreate(newBackgroundColor);

    if (_targetPalette.backgroundColor.toARGB32() == newBackgroundColor.toARGB32()) {
      return; // No redundant transition if target hasn't changed
    }

    _currentPalette = _activePalette;
    _targetPalette = nextPalette;

    _controller.forward(from: 0.0);
  }

  void _onAnimationTick() {
    _activePalette = AdaptiveColorPalette.lerp(
      _currentPalette,
      _targetPalette,
      _animation.value,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
