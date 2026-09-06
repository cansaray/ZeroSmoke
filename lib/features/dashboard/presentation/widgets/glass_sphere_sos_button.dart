import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'urge_button.dart';
import '../providers/sos_ui_provider.dart';

class GlassSphereSOSButton extends ConsumerStatefulWidget {
  final Color primaryColor;

  const GlassSphereSOSButton({
    super.key,
    this.primaryColor = const Color(0xFF38B273),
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

  @override
  void initState() {
    super.initState();
    // Continuous breathing/pulsing scale effect
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _pulseGlow = Tween<double>(begin: 0.25, end: 0.55).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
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
          // Shrunk scale by 10% (0.81 instead of 0.90)
          final double currentScale = (isPressed ? 0.92 : _pulseScale.value) * 0.81;
          final double glowOpacity = isPressed ? 0.70 : _pulseGlow.value;

          return Transform.scale(
            scale: currentScale,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.red.withValues(alpha: glowOpacity),
                    blurRadius: 28 + (glowOpacity * 10),
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: widget.primaryColor.withValues(alpha: 0.25),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(39),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      // Dynamic Glass Base with Red Tint and Dynamic Theme Ring Stroke
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color.lerp(
                              Colors.white.withValues(alpha: 0.25),
                              widget.primaryColor.withValues(alpha: 0.55),
                              _pulseController.value,
                            )!,
                            width: 1.5,
                          ),
                          gradient: RadialGradient(
                            colors: <Color>[
                              Colors.red.withValues(alpha: 0.45),
                              Colors.red.withValues(alpha: 0.20),
                            ],
                          ),
                        ),
                      ),

                      // Intense Shimmer Effect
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
                                  Colors.white,
                                  Colors.transparent,
                                ],
                                stops: <double>[
                                  (_shimmerController.value - 0.15).clamp(0.0, 1.0),
                                  _shimmerController.value,
                                  (_shimmerController.value + 0.15).clamp(0.0, 1.0),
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
