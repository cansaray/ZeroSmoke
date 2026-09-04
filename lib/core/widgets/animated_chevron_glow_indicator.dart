import 'package:flutter/material.dart';

/// A modular, high-performance animated chevron indicator widget with
/// smooth 0 to 180-degree rotation and a subtle 200ms expanding glow ring micro-interaction.
class AnimatedChevronGlowIndicator extends StatefulWidget {
  final bool isExpanded;
  final Color activeColor;
  final Color inactiveColor;
  final Duration rotationDuration;
  final Duration glowDuration;

  const AnimatedChevronGlowIndicator({
    super.key,
    required this.isExpanded,
    required this.activeColor,
    this.inactiveColor = Colors.white60,
    this.rotationDuration = const Duration(milliseconds: 300),
    this.glowDuration = const Duration(milliseconds: 200),
  });

  @override
  State<AnimatedChevronGlowIndicator> createState() => _AnimatedChevronGlowIndicatorState();
}

class _AnimatedChevronGlowIndicatorState extends State<AnimatedChevronGlowIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: widget.glowDuration,
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 8.0).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeOutQuart,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedChevronGlowIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isExpanded != widget.isExpanded) {
      if (widget.isExpanded) {
        _glowController.forward(from: 0.0).then((_) {
          if (mounted) {
            _glowController.reverse();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (BuildContext context, Widget? child) {
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.isExpanded
                ? widget.activeColor.withValues(alpha: 0.12)
                : Colors.transparent,
            boxShadow: widget.isExpanded && _glowAnimation.value > 0
                ? <BoxShadow>[
                    BoxShadow(
                      color: widget.activeColor.withValues(alpha: 0.45),
                      blurRadius: _glowAnimation.value,
                      spreadRadius: _glowAnimation.value * 0.4,
                    ),
                  ]
                : null,
          ),
          child: AnimatedRotation(
            turns: widget.isExpanded ? 0.5 : 0.0,
            duration: widget.rotationDuration,
            curve: Curves.easeOutQuart,
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: widget.isExpanded ? widget.activeColor : widget.inactiveColor,
              size: 22,
            ),
          ),
        );
      },
    );
  }
}
