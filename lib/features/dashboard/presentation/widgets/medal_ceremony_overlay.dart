import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/services/sensory_manager.dart';
import '../../../achievements/domain/models/achievement_model.dart';

enum RevealPhase {
  initialNotice,
  enterSpinScale,
  flipToBack,
  holdBack,
  flipToFront,
  holdFront,
  exitScaleFade,
  completed,
}

/// Cinematic, Borderless 3D Medal Reveal Sequence Widget
class MedalCeremonyOverlay extends StatefulWidget {
  final Achievement medal;
  final DateTime quitDate;
  final String? userName;
  final VoidCallback onAccept;

  const MedalCeremonyOverlay({
    super.key,
    required this.medal,
    required this.quitDate,
    this.userName,
    required this.onAccept,
  });

  @override
  State<MedalCeremonyOverlay> createState() => _MedalCeremonyOverlayState();
}

class _MedalCeremonyOverlayState extends State<MedalCeremonyOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  RevealPhase _phase = RevealPhase.initialNotice;
  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _startRevealSequence() {
    SensoryManager.instance.playCardFlipOrUnlock();
    HapticFeedback.heavyImpact();

    // Phase 1 (Enter): Hide texts. Medal asset scales up 0.0 -> 1.0 + spins Z-axis (2 rotations) over 1500ms
    setState(() {
      _phase = RevealPhase.enterSpinScale;
    });

    _animController.stop();
    _animController.duration = const Duration(milliseconds: 1500);
    _animController.reset();

    late AnimationStatusListener listener;
    listener = (AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _animController.removeStatusListener(listener);
        _runFlipToBack();
      }
    };
    _animController.addStatusListener(listener);
    _animController.forward();
  }

  void _runFlipToBack() {
    // Phase 2 (Flip to Back): Y-axis flip 0 -> 180 deg over 800ms
    if (!mounted) return;
    setState(() {
      _phase = RevealPhase.flipToBack;
    });

    _animController.stop();
    _animController.duration = const Duration(milliseconds: 800);
    _animController.reset();

    late AnimationStatusListener listener;
    listener = (AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _animController.removeStatusListener(listener);
        _runHoldBack();
      }
    };
    _animController.addStatusListener(listener);
    _animController.forward();
  }

  void _runHoldBack() {
    // Phase 3 (Hold 5s): Pause for exactly 5 seconds displaying back in Glassmorphism style
    if (!mounted) return;
    setState(() {
      _phase = RevealPhase.holdBack;
    });

    _holdTimer?.cancel();
    _holdTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        _runFlipToFront();
      }
    });
  }

  void _runFlipToFront() {
    // Phase 4 (Flip to Front): Y-axis flip 180 -> 0 deg over 800ms
    if (!mounted) return;
    setState(() {
      _phase = RevealPhase.flipToFront;
    });

    _animController.stop();
    _animController.duration = const Duration(milliseconds: 800);
    _animController.reset();

    late AnimationStatusListener listener;
    listener = (AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _animController.removeStatusListener(listener);
        _runHoldFront();
      }
    };
    _animController.addStatusListener(listener);
    _animController.forward();
  }

  void _runHoldFront() {
    // Phase 5 (Hold 3s): Pause for exactly 3 seconds to let user admire front
    if (!mounted) return;
    setState(() {
      _phase = RevealPhase.holdFront;
    });

    _holdTimer?.cancel();
    _holdTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _runExitScaleFade();
      }
    });
  }

  void _runExitScaleFade() {
    // Phase 6 (Exit): Scale 1.0 -> 0.0 + Fade out over 800ms
    if (!mounted) return;
    setState(() {
      _phase = RevealPhase.exitScaleFade;
    });

    _animController.stop();
    _animController.duration = const Duration(milliseconds: 800);
    _animController.reset();

    late AnimationStatusListener listener;
    listener = (AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _animController.removeStatusListener(listener);
        if (mounted) {
          setState(() {
            _phase = RevealPhase.completed;
          });
          widget.onAccept();
        }
      }
    };
    _animController.addStatusListener(listener);
    _animController.forward();
  }

  void _handleUserTap() {
    if (_phase == RevealPhase.initialNotice) {
      _startRevealSequence();
    } else if (_phase == RevealPhase.holdBack) {
      _holdTimer?.cancel();
      _runFlipToFront();
    } else if (_phase == RevealPhase.holdFront) {
      _holdTimer?.cancel();
      _runExitScaleFade();
    }
  }

  String _formatUnlockDate(DateTime quitDate, int days) {
    final DateTime unlockDate = quitDate.add(Duration(days: days));
    return "${unlockDate.day.toString().padLeft(2, '0')}.${unlockDate.month.toString().padLeft(2, '0')}.${unlockDate.year}";
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == RevealPhase.initialNotice) {
      return _buildInitialNotice();
    }

    return GestureDetector(
      onTap: _handleUserTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 280,
        height: 280,
        color: Colors.transparent, // Completely borderless against dark background #0B0E14
        alignment: Alignment.center,
        child: AnimatedBuilder(
          animation: _animController,
          builder: (BuildContext context, Widget? child) {
            final double val = _animController.value;

            if (_phase == RevealPhase.enterSpinScale) {
              // Phase 1 (Enter): Scale 0.0 -> 1.0 + Spin Z-axis 2 full rotations (4 * pi)
              final double scale = Curves.easeOutBack.transform(val);
              final double angleZ = 4 * pi * val; // 2 full rotations (720 deg)
              final double opacity = val.clamp(0.0, 1.0);

              return Opacity(
                opacity: opacity,
                child: Transform(
                  transform: Matrix4.identity()
                    ..scale(scale)
                    ..rotateZ(angleZ),
                  alignment: Alignment.center,
                  child: _buildMedalAssetOnly(),
                ),
              );
            } else if (_phase == RevealPhase.flipToBack) {
              // Phase 2 (Flip to Back): Y-axis 0 -> 180 degrees (0 -> pi)
              final double angleY = pi * Curves.easeInOutCubic.transform(val);
              final bool isBackFacing = angleY >= pi / 2;

              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angleY),
                alignment: Alignment.center,
                child: isBackFacing
                    ? Transform(
                        transform: Matrix4.identity()..rotateY(pi),
                        alignment: Alignment.center,
                        child: _buildGlassmorphicBackCard(),
                      )
                    : _buildMedalAssetOnly(),
              );
            } else if (_phase == RevealPhase.holdBack) {
              // Phase 3 (Hold 5s): Display Back in Glassmorphism style
              return _buildGlassmorphicBackCard();
            } else if (_phase == RevealPhase.flipToFront) {
              // Phase 4 (Flip to Front): Y-axis 180 -> 0 degrees (pi -> 0)
              final double angleY = pi * (1.0 - Curves.easeInOutCubic.transform(val));
              final bool isBackFacing = angleY >= pi / 2;

              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angleY),
                alignment: Alignment.center,
                child: isBackFacing
                    ? Transform(
                        transform: Matrix4.identity()..rotateY(pi),
                        alignment: Alignment.center,
                        child: _buildGlassmorphicBackCard(),
                      )
                    : _buildFrontSideWithDetails(),
              );
            } else if (_phase == RevealPhase.holdFront) {
              // Phase 5 (Hold 3s): Display Front to admire
              return _buildFrontSideWithDetails();
            } else if (_phase == RevealPhase.exitScaleFade) {
              // Phase 6 (Exit): Scale 1.0 -> 0.0 + Fade out over 800ms
              final double scale = (1.0 - Curves.easeInBack.transform(val)).clamp(0.0, 1.0);
              final double opacity = (1.0 - val).clamp(0.0, 1.0);

              return Opacity(
                opacity: opacity,
                child: Transform(
                  transform: Matrix4.identity()..scale(scale),
                  alignment: Alignment.center,
                  child: _buildFrontSideWithDetails(),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildInitialNotice() {
    return Container(
      width: 280,
      height: 280,
      color: Colors.transparent, // Completely borderless against dark background #0B0E14
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF9F1C).withValues(alpha: 0.15),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFFFF9F1C).withValues(alpha: 0.35),
                  blurRadius: 25,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 42,
              color: Color(0xFFFF9F1C),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "YENİ MADALYA KAZANDIN",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFFF9F1C),
              letterSpacing: 2.2,
              shadows: <Shadow>[
                Shadow(
                  color: const Color(0xFFFF9F1C).withValues(alpha: 0.6),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.medal.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode).toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: _startRevealSequence,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.7),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.35),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 18,
                    color: Color(0xFF00D4FF),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "GÖRÜNTÜLE",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF00D4FF),
                      letterSpacing: 1.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedalAssetOnly() {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF00D4FF).withValues(alpha: 0.45),
            blurRadius: 35,
            spreadRadius: 6,
          ),
          BoxShadow(
            color: const Color(0xFFFF9F1C).withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Image.asset(
        widget.medal.assetPath,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildGlassmorphicBackCard() {
    final String dateStr = _formatUnlockDate(widget.quitDate, widget.medal.requiredDays);
    final String displayName = (widget.userName != null && widget.userName!.trim().isNotEmpty)
        ? widget.userName!
        : "Savaşçı";

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: 270,
          height: 270,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: const Color(0xFF0B0E14).withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF00D4FF).withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.25),
                blurRadius: 30,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: const Color(0xFFFF9F1C).withValues(alpha: 0.15),
                blurRadius: 15,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 14,
                    color: Color(0xFF00D4FF),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      displayName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF00D4FF),
                        letterSpacing: 1.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.medal.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode).toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.rajdhani(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.4,
                  shadows: <Shadow>[
                    Shadow(
                      color: const Color(0xFFFF9F1C).withValues(alpha: 0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9F1C).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFF9F1C).withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  "Kazanıldı: $dateStr",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF9F1C),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.medal.getLocalizedDescription(ProviderScope.containerOf(context).read(localeProvider).languageCode),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: const Color(0xFFCBD5E1),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrontSideWithDetails() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.45),
                blurRadius: 35,
                spreadRadius: 6,
              ),
              BoxShadow(
                color: const Color(0xFFFF9F1C).withValues(alpha: 0.25),
                blurRadius: 20,
              ),
            ],
          ),
          child: Image.asset(
            widget.medal.assetPath,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          widget.medal.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode).toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.rajdhani(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1.4,
            shadows: <Shadow>[
              Shadow(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.6),
                blurRadius: 12,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.medal.getLocalizedDescription(ProviderScope.containerOf(context).read(localeProvider).languageCode),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: const Color(0xFFCBD5E1),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

typedef Cinematic3DMedalRevealWidget = MedalCeremonyOverlay;
