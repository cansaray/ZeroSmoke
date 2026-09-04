import 'package:flutter/material.dart';

/// A battery-optimized, lifecycle-aware Material 3 Badge widget with
/// GPU rasterization isolation (`RepaintBoundary`) and critical threshold pulse animation.
class AnimatedBadge extends StatefulWidget {
  final int count;
  final Color backgroundColor;
  final Color textColor;
  final Duration duration;
  final Curve curve;
  final int criticalThreshold;

  const AnimatedBadge({
    super.key,
    required this.count,
    this.backgroundColor = const Color(0xFF00E5FF),
    this.textColor = Colors.black,
    this.duration = const Duration(milliseconds: 380),
    this.curve = Curves.elasticOut,
    this.criticalThreshold = 5,
  });

  @override
  State<AnimatedBadge> createState() => _AnimatedBadgeState();
}

class _AnimatedBadgeState extends State<AnimatedBadge>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pulseAnimation = Tween<double>(begin: 0.0, end: 6.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _updatePulseState();
  }

  @override
  void didUpdateWidget(covariant AnimatedBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      _updatePulseState();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Pause animation when app enters background or inactive state to save battery
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (widget.count > widget.criticalThreshold && !_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    }
  }

  void _updatePulseState() {
    if (widget.count > widget.criticalThreshold) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isVisible = widget.count > 0;
    final bool isCritical = widget.count > widget.criticalThreshold;

    return AnimatedSwitcher(
      duration: widget.duration,
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: widget.curve,
      switchOutCurve: Curves.easeInBack,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      child: isVisible
          ? RepaintBoundary(
              key: ValueKey<int>(widget.count),
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (BuildContext context, Widget? child) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isCritical
                          ? <BoxShadow>[
                              BoxShadow(
                                color: widget.backgroundColor.withValues(alpha: 0.60),
                                blurRadius: 8 + _pulseAnimation.value,
                                spreadRadius: _pulseAnimation.value * 0.5,
                              ),
                            ]
                          : null,
                    ),
                    child: child,
                  );
                },
                child: Badge(
                  label: Text(
                    '${widget.count}',
                    style: TextStyle(
                      color: widget.textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  backgroundColor: widget.backgroundColor,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                ),
              ),
            )
          : const SizedBox.shrink(key: ValueKey<String>('empty_badge')),
    );
  }
}
