import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';

final greetingTriggerProvider = StateProvider<int>((ref) => 0);

class InteractiveGreetingBanner extends ConsumerStatefulWidget {
  const InteractiveGreetingBanner({super.key});

  @override
  ConsumerState<InteractiveGreetingBanner> createState() => _InteractiveGreetingBannerState();
}

class _InteractiveGreetingBannerState extends ConsumerState<InteractiveGreetingBanner>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _pulseController;
  Timer? _hideTimer;
  int _lastTrigger = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Auto-trigger on app start / screen mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAnimation();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _playAnimation() {
    HapticFeedback.lightImpact();
    _hideTimer?.cancel();
    _pulseController.stop();
    _pulseController.reset();

    _controller.forward(from: 0.0).then((_) {
      // Pulse 3 times (each cycle 600ms reverse: true -> total 1800ms)
      _pulseController.repeat(count: 3, reverse: true);
      _hideTimer = Timer(const Duration(milliseconds: 1800), () {
        if (mounted) {
          _pulseController.stop();
          _controller.reverse();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(greetingTriggerProvider, (int? previous, int next) {
      if (next != _lastTrigger) {
        _lastTrigger = next;
        _playAnimation();
      }
    });

    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _pulseController]),
      builder: (context, child) {
        if (_controller.value == 0.0 && !_controller.isAnimating) {
          return const SizedBox.shrink();
        }

        final double slideVal = Curves.easeOutCubic.transform(_controller.value);
        final double opacityVal = Curves.easeIn.transform(_controller.value);

        double scaleVal = 1.0;
        if (_pulseController.isAnimating || _pulseController.value > 0) {
          final double p = _pulseController.value;
          scaleVal = 1.0 + (0.05 * math.sin(p * math.pi));
        }

        final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
        final user = ref.watch(currentUserProvider);
        final String? rawName = user?.displayName;
        final String userName = (rawName != null && rawName.trim().isNotEmpty)
            ? rawName.trim().split(' ').first
            : "";

        final now = DateTime.now();
        final int currentHour = now.hour;
        final l10n = AppLocalizations.of(context)!;

        String greetingMessage;
        if (userName.isEmpty) {
          greetingMessage = l10n.greetingWelcome;
        } else {
          if (currentHour >= 5 && currentHour < 12) {
            greetingMessage = l10n.greetingMorning(userName);
          } else if (currentHour >= 12 && currentHour < 18) {
            greetingMessage = l10n.greetingAfternoon(userName);
          } else if (currentHour >= 18 && currentHour < 23) {
            greetingMessage = l10n.greetingEvening(userName);
          } else {
            greetingMessage = l10n.greetingNight(userName);
          }
        }

        final Color textColor = dayCycleTheme.isLightPhase
            ? const Color(0xFF1E293B)
            : Colors.white;

        return Positioned(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 4,
          left: 24,
          right: 24,
          child: IgnorePointer(
            child: Transform.translate(
              offset: Offset(0, -18 * (1.0 - slideVal)),
              child: Opacity(
                opacity: opacityVal,
                child: Transform.scale(
                  scale: scaleVal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        currentHour >= 5 && currentHour < 12
                            ? Icons.wb_sunny_rounded
                            : currentHour >= 12 && currentHour < 18
                                ? Icons.wb_sunny_outlined
                                : Icons.nightlight_round_rounded,
                        size: 15,
                        color: dayCycleTheme.accentColor,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          greetingMessage,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                offset: const Offset(0, 1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
