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
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseGlow;

  static const Color kCoralRed = Color(0xFFEF4444);
  static const Color kDeepCoral = Color(0xFFDC2626);

  @override
  void initState() {
    super.initState();
    // Single unified controller drives pulse, glow, and shimmer efficiently
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    final CurvedAnimation curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _pulseScale = Tween<double>(begin: 0.96, end: 1.04).animate(curved);
    _pulseGlow = Tween<double>(begin: 0.28, end: 0.62).animate(curved);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isPressed = ref.watch(sosPressedProvider);

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: const UrgeButton(isLarge: true),
        builder: (BuildContext context, Widget? child) {
          final double currentScale = (isPressed ? 0.90 : _pulseScale.value) * 0.85;
          final double glowOpacity = isPressed ? 0.78 : _pulseGlow.value;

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
                        blurRadius: 20 + (glowOpacity * 10),
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: kDeepCoral.withValues(alpha: 0.35),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    // Glass Base with Vibrant Red/Coral Tint (no nested BackdropFilter)
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Color.lerp(
                            Colors.white.withValues(alpha: 0.35),
                            kCoralRed.withValues(alpha: 0.75),
                            _controller.value,
                          )!,
                          width: 1.5,
                        ),
                        gradient: RadialGradient(
                          center: const Alignment(-0.25, -0.3),
                          radius: 0.95,
                          colors: <Color>[
                            kCoralRed.withValues(alpha: 0.78),
                            kDeepCoral.withValues(alpha: 0.52),
                            const Color(0xFF7F1D1D).withValues(alpha: 0.65),
                          ],
                        ),
                      ),
                    ),

                    // Subtle Specular Highlight driven by the same controller
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment(-1.2 + (_controller.value * 2.4), -1.0),
                            end: Alignment(0.2 + (_controller.value * 1.4), 1.0),
                            colors: <Color>[
                              Colors.transparent,
                              Colors.white.withValues(alpha: 0.22),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // SOS Core Button (cached child, never rebuilt per frame)
                    if (child != null) child,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
