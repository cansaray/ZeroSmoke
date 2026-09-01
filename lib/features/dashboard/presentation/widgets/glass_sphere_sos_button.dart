import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'urge_button.dart';
import '../providers/sos_ui_provider.dart';

class GlassSphereSOSButton extends ConsumerStatefulWidget {
  const GlassSphereSOSButton({super.key});

  @override
  ConsumerState<GlassSphereSOSButton> createState() => _GlassSphereSOSButtonState();
}

class _GlassSphereSOSButtonState extends ConsumerState<GlassSphereSOSButton> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isPressed = ref.watch(sosPressedProvider);

    return RepaintBoundary(
      child: Container(
        width: 86,
        height: 86,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.red.withValues(alpha: isPressed ? 0.6 : 0.3),
              blurRadius: 30,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(43),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glass Base with Red Tint
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    gradient: RadialGradient(
                      colors: [
                        Colors.red.withValues(alpha: 0.4),
                        Colors.red.withValues(alpha: 0.2),
                      ],
                    ),
                  ),
                ),
                
                // Intense Shimmer (Noticeable)
                AnimatedBuilder(
                  animation: _shimmerController,
                  builder: (context, child) {
                    return ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: const [
                            Colors.transparent,
                            Colors.white,
                            Colors.transparent,
                          ],
                          stops: [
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

                // SOS Core
                const UrgeButton(isLarge: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
