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

class AppBarGreetingBanner extends ConsumerStatefulWidget {
  const AppBarGreetingBanner({super.key});

  @override
  ConsumerState<AppBarGreetingBanner> createState() => _AppBarGreetingBannerState();
}

class _AppBarGreetingBannerState extends ConsumerState<AppBarGreetingBanner>
    with TickerProviderStateMixin {
  late AnimationController _expandController;
  late AnimationController _pulseController;
  Timer? _hideTimer;
  int _lastTrigger = 0;

  @override
  void initState() {
    super.initState();
    // Yavaş ve akıcı bir yürüyen yazı efekti için süre 1200ms'e çıkarıldı
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAnimation();
    });
  }

  @override
  void dispose() {
    _expandController.dispose();
    _pulseController.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _playAnimation() {
    HapticFeedback.lightImpact();
    _hideTimer?.cancel();
    _pulseController.stop();
    _pulseController.reset();

    _expandController.forward(from: 0.0).then((_) {
      // 3 defa pulse yapması
      _pulseController.repeat(count: 3, reverse: true);
      _hideTimer = Timer(const Duration(milliseconds: 2500), () {
        if (mounted) {
          _pulseController.stop();
          _expandController.reverse();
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
      animation: Listenable.merge([_expandController, _pulseController]),
      builder: (context, child) {
        if (_expandController.value == 0.0 && !_expandController.isAnimating) {
          return const SizedBox.shrink();
        }

        final double expandVal = Curves.easeInOutCubic.transform(_expandController.value);
        final double opacityVal = Curves.easeInOut.transform(_expandController.value);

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

        return ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: expandVal,
            child: Opacity(
              opacity: opacityVal,
              child: Transform.scale(
                scale: scaleVal,
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        currentHour >= 5 && currentHour < 12
                            ? Icons.wb_sunny_rounded
                            : currentHour >= 12 && currentHour < 18
                                ? Icons.wb_sunny_outlined
                                : Icons.nightlight_round_rounded,
                        size: 14,
                        color: dayCycleTheme.accentColor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        greetingMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              offset: const Offset(0, 1),
                              blurRadius: 3,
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
        );
      },
    );
  }
}
