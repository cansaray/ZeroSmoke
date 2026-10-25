import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated Mood Emoji Widget with level-based motion (Bounce, Scale, Shake, Sway)
class AnimatedMoodEmoji extends StatefulWidget {
  final String emoji;
  final int level;
  final double size;
  final int seconds;
  final bool isRolling;

  const AnimatedMoodEmoji({
    super.key,
    required this.emoji,
    required this.level,
    required this.seconds,
    this.size = 26,
    this.isRolling = false,
  });

  @override
  State<AnimatedMoodEmoji> createState() => _AnimatedMoodEmojiState();
}

class _AnimatedMoodEmojiState extends State<AnimatedMoodEmoji>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedMoodEmoji oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emoji != widget.emoji) {
      _controller.forward(from: 0.0);
    }
    // Suppress bounce/jump motion if rolling
    if (!widget.isRolling && oldWidget.seconds != widget.seconds) {
      if (widget.seconds == 0 ||
          widget.seconds == 15 ||
          widget.seconds == 30 ||
          widget.seconds == 45) {
        if (!_controller.isAnimating) {
          _controller.forward(from: 0.0);
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double dx = 0.0;
        double dy = 0.0;
        double scale = 1.0;

        // If rolling, ignore level-based bounce/jump animation
        if (!widget.isRolling) {
          if (widget.level == 4) {
            dy = -8.0 * math.sin(_controller.value * math.pi);
            scale = 1.0 + 0.1 * math.sin(_controller.value * math.pi);
          } else if (widget.level == 3) {
            scale = 1.0 + 0.25 * math.sin(_controller.value * math.pi);
          } else if (widget.level == 2) {
            dx = 3.0 * math.sin(_controller.value * 4 * math.pi);
          } else {
            dy = 4.0 * math.sin(_controller.value * math.pi);
          }
        }

        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                widget.emoji,
                style: TextStyle(
                  fontSize: widget.size,
                  shadows: const [
                    Shadow(color: Colors.white24, blurRadius: 10)
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
