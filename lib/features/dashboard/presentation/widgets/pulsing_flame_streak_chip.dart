import 'package:flutter/material.dart';

import '../providers/willpower_streak_provider.dart';

/// Micro-interaction widget rendering the Willpower Streak Chip with a continuous
/// 2-second breathing pulse glow and clean lifecycle pause handling.
class PulsingFlameStreakChip extends StatefulWidget {
  final WillpowerStreakData streakData;

  const PulsingFlameStreakChip({
    super.key,
    required this.streakData,
  });

  @override
  State<PulsingFlameStreakChip> createState() => _PulsingFlameStreakChipState();
}

class _PulsingFlameStreakChipState extends State<PulsingFlameStreakChip>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    _pulseController.repeat(reverse: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _pulseController.stop(canceled: false);
    } else if (state == AppLifecycleState.resumed && mounted) {
      _pulseController.repeat(reverse: true);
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
    final bool isSaverActive = widget.streakData.isStreakSaverActive;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (BuildContext context, Widget? child) {
        final double pulseValue = _pulseAnimation.value;
        final double spreadRadius = 1.0 + (pulseValue * 3.5);
        final double blurRadius = 8.0 + (pulseValue * 6.0);
        final double glowOpacity = 0.20 + (pulseValue * 0.30);

        final Color glowColor = isSaverActive
            ? const Color(0xFF38BDF8) // Shield Sky Blue glow for Streak Saver
            : const Color(0xFFFF6D00); // Flame Orange glow

        final Color borderColor = isSaverActive
            ? const Color(0xFF38BDF8).withValues(alpha: 0.6)
            : const Color(0xFF69F0AE).withValues(alpha: 0.5);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: <Color>[
                (isSaverActive ? const Color(0xFF38BDF8) : const Color(0xFF69F0AE))
                    .withValues(alpha: 0.15),
                (isSaverActive ? const Color(0xFF818CF8) : const Color(0xFF00E5FF))
                    .withValues(alpha: 0.15),
              ],
            ),
            border: Border.all(color: borderColor),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: glowColor.withValues(alpha: glowOpacity),
                blurRadius: blurRadius,
                spreadRadius: spreadRadius,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                isSaverActive ? '🛡️' : '🔥',
                style: TextStyle(
                  fontSize: 14 + (pulseValue * 2.0),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                widget.streakData.statusText.isEmpty
                    ? '${widget.streakData.streakDays} Gün'
                    : widget.streakData.statusText,
                style: TextStyle(
                  color: isSaverActive ? const Color(0xFF38BDF8) : const Color(0xFFF8FAFC),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  shadows: <Shadow>[
                    Shadow(
                      color: glowColor.withValues(alpha: 0.8),
                      blurRadius: 4 + (pulseValue * 4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
