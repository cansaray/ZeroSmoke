import 'package:flutter/material.dart';

/// A performant, self-contained animated Material 3 Badge widget with
/// organic bouncy pop-in and scale-down dismiss micro-interactions.
class AnimatedBadge extends StatelessWidget {
  final int count;
  final Color backgroundColor;
  final Color textColor;
  final Duration duration;
  final Curve curve;

  const AnimatedBadge({
    super.key,
    required this.count,
    this.backgroundColor = const Color(0xFF00E5FF),
    this.textColor = Colors.black,
    this.duration = const Duration(milliseconds: 380),
    this.curve = Curves.elasticOut,
  });

  @override
  Widget build(BuildContext context) {
    final bool isVisible = count > 0;

    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: curve,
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
          ? KeyedSubtree(
              key: ValueKey<int>(count),
              child: Badge(
                label: Text(
                  '$count',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
                backgroundColor: backgroundColor,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
            )
          : const SizedBox.shrink(key: ValueKey<String>('empty_badge')),
    );
  }
}
