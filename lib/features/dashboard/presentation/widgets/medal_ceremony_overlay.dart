import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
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

    // Phase 1: Enter (Spin Z-axis 2 rotations + Scale 0.0 -> 1.0 over 1500ms)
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
    // Phase 2: Flip to Back (Y-axis 0 -> 180 deg over 800ms)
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
    // Phase 3: Hold Back 5s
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
    // Phase 4: Flip to Front (Y-axis 180 -> 0 deg over 800ms)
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
    // Phase 5: Hold Front 3s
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
    // Phase 6: Exit (Scale 1.0 -> 0.0 + Fade Out over 800ms)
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
        color: Colors.transparent, // Completely borderless against dark #0B0E14
        alignment: Alignment.center,
        child: AnimatedBuilder(
          animation: _animController,
          builder: (BuildContext context, Widget? child) {
            final double val = _animController.value;

            if (_phase == RevealPhase.enterSpinScale) {
              // Phase 1: Enter (Scale 0.0 -> 1.0 + Spin Z-axis 2 full rotations)
              final double scale = Curves.easeOutCubic.transform(val);
              final double angleZ = 4 * pi * val; // 2 full rotations (720 deg)
              final double opacity = val.clamp(0.0, 1.0);

              return Opacity(
                opacity: opacity,
                child: Transform(
                  transform: Matrix4.identity()
                    ..scale(scale)
                    ..rotateZ(angleZ),
                  alignment: Alignment.center,
                  child: _buildFrontSide(),
                ),
              );
            } else if (_phase == RevealPhase.flipToBack) {
              // Phase 2: Flip Y-axis 0 to 180 degrees (0 -> pi)
              final double angleY = pi * val;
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
                        child: _buildBackSide(),
                      )
                    : _buildFrontSide(),
              );
            } else if (_phase == RevealPhase.holdBack) {
              // Phase 3: Hold Back
              return _buildBackSide();
            } else if (_phase == RevealPhase.flipToFront) {
              // Phase 4: Flip Y-axis 180 to 0 degrees (pi -> 0)
              final double angleY = pi * (1.0 - val);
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
                        child: _buildBackSide(),
                      )
                    : _buildFrontSide(),
              );
            } else if (_phase == RevealPhase.holdFront) {
              // Phase 5: Hold Front
              return _buildFrontSide();
            } else if (_phase == RevealPhase.exitScaleFade) {
              // Phase 6: Exit (Scale 1.0 -> 0.0 + Fade Out)
              final double scale = (1.0 - val).clamp(0.0, 1.0);
              final double opacity = (1.0 - val).clamp(0.0, 1.0);

              return Opacity(
                opacity: opacity,
                child: Transform(
                  transform: Matrix4.identity()..scale(scale),
                  alignment: Alignment.center,
                  child: _buildFrontSide(),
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
      color: Colors.transparent,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF9F1C).withValues(alpha: 0.15),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFFFF9F1C).withValues(alpha: 0.3),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 36,
              color: Color(0xFFFF9F1C),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            "YENİ MADALYA KAZANDIN",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFFF9F1C),
              letterSpacing: 2.0,
              shadows: <Shadow>[
                Shadow(
                  color: const Color(0xFFFF9F1C).withValues(alpha: 0.5),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.medal.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 18),
          InkWell(
            onTap: _startRevealSequence,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.6),
                  width: 1.2,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.25),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 16,
                    color: Color(0xFF00D4FF),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "GÖRÜNTÜLE",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF00D4FF),
                      letterSpacing: 1.5,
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

  Widget _buildBackSide() {
    final String dateStr = _formatUnlockDate(widget.quitDate, widget.medal.requiredDays);
    final String displayName = (widget.userName != null && widget.userName!.trim().isNotEmpty)
        ? widget.userName!
        : "Savaşçı";

    return Container(
      width: 260,
      height: 260,
      color: Colors.transparent,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            displayName.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF00D4FF),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.medal.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Kazanıldı: $dateStr",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFF9F1C),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.medal.description,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: const Color(0xFF94A3B8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontSide() {
    return Container(
      width: 260,
      height: 260,
      color: Colors.transparent,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.4),
                  blurRadius: 28,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Image.asset(
              widget.medal.assetPath,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.medal.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.medal.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: const Color(0xFF94A3B8),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

typedef Cinematic3DMedalRevealWidget = MedalCeremonyOverlay;
