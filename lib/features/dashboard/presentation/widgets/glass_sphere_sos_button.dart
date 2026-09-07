import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'urge_button.dart';
import '../providers/sos_ui_provider.dart';

class GlassSphereSOSButton extends ConsumerStatefulWidget {
  final Color primaryColor;

  const GlassSphereSOSButton({
    super.key,
    this.primaryColor = const Color(0xFFEF4444),
  });

  @override
  ConsumerState<GlassSphereSOSButton> createState() => _GlassSphereSOSButtonState();
}

class _GlassSphereSOSButtonState extends ConsumerState<GlassSphereSOSButton>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _shimmerController;

  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseGlow;

  static const Color kCoralRed = Color(0xFFEF4444);
  static const Color kDeepCoral = Color(0xFFDC2626);

  @override
  void initState() {
    super.initState();
    // Continuous breathing/pulsing scale & glow effect
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _pulseGlow = Tween<double>(begin: 0.30, end: 0.65).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isPressed = ref.watch(sosPressedProvider);

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (BuildContext context, Widget? child) {
          final double currentScale = (isPressed ? 0.90 : _pulseScale.value) * 0.85;
          final double glowOpacity = isPressed ? 0.80 : _pulseGlow.value;

          return Transform.scale(
            scale: currentScale,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: kCoralRed.withValues(alpha: glowOpacity),
                    blurRadius: 24 + (glowOpacity * 12),
                    spreadRadius: 3,
                  ),
                  BoxShadow(
                    color: kDeepCoral.withValues(alpha: 0.40),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      // Glass Base with Vibrant Red/Coral Tint
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color.lerp(
                              Colors.white.withValues(alpha: 0.35),
                              kCoralRed.withValues(alpha: 0.70),
                              _pulseController.value,
                            )!,
                            width: 1.5,
                          ),
                          gradient: RadialGradient(
                            colors: <Color>[
                              kCoralRed.withValues(alpha: 0.60),
                              kDeepCoral.withValues(alpha: 0.30),
                            ],
                          ),
                        ),
                      ),

                      // Shimmer Effect
                      AnimatedBuilder(
                        animation: _shimmerController,
                        builder: (BuildContext context, Widget? child) {
                          return ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (Rect bounds) {
                              return LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: const <Color>[
                                  Colors.transparent,
                                  Colors.white38,
                                  Colors.transparent,
                                ],
                                stops: <double>[
                                  (_shimmerController.value - 0.20).clamp(0.0, 1.0),
                                  _shimmerController.value,
                                  (_shimmerController.value + 0.20).clamp(0.0, 1.0),
                                ],
                              ).createShader(bounds);
                            },
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white10,
                              ),
                            ),
                          );
                        },
                      ),

                      // SOS Core Button
                      const UrgeButton(isLarge: true),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
