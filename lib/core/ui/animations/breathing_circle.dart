import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/dashboard/presentation/providers/audio_settings_provider.dart';

class BreathingCircle extends ConsumerStatefulWidget {
  final bool playSound;
  const BreathingCircle({super.key, this.playSound = true});

  @override
  ConsumerState<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends ConsumerState<BreathingCircle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    if (widget.playSound) {
      _controller.addStatusListener((status) async {
        final customPath = ref.read(customAudioPathProvider);
        Source source = AssetSource('audio/success.mp3');
        if (customPath != null) {
          source = DeviceFileSource(customPath);
        }

        if (status == AnimationStatus.forward) {
          await _audioPlayer.play(source, volume: 0.1);
        } else if (status == AnimationStatus.reverse) {
          if (customPath == null) {
             await _audioPlayer.play(AssetSource('audio/crisis.mp3'), volume: 0.05);
          } else {
             await _audioPlayer.play(source, volume: 0.05);
          }
        }
      });
    }

    _controller.addListener(_handleHaptics);
  }

  void _handleHaptics() {
    if (!mounted) return;
    
    final double value = _controller.value;
    final status = _controller.status;

    // Haptic Breathing Guide: 
    // Inhale (forward): Smooth increase feel (using selectionClick at intensity points)
    // Exhale (reverse): Stepper decrease feel (using lightImpact more frequently)
    
    if (status == AnimationStatus.forward) {
      if ((value * 10).toInt() != ((_controller.lastElapsedDuration?.inMilliseconds ?? 0) / 400).toInt()) {
         // Subtle pulses during inhale
         if (value > 0.2 && value < 0.9) {
           HapticFeedback.selectionClick();
         }
      }
    } else if (status == AnimationStatus.reverse) {
      // Stepper pulses during exhale
      if ((value * 15).toInt() % 3 == 0) {
        HapticFeedback.lightImpact();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Container(
                width: 200 + (100 * _animation.value),
                height: 200 + (100 * _animation.value),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.cyanAccent.withOpacity(0.5 * (1 - _animation.value * 0.5)),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 100 + (50 * _animation.value),
                    height: 100 + (50 * _animation.value),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.cyanAccent.withOpacity(0.3), width: 2),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
          Text(
            _controller.status == AnimationStatus.forward ? "Nefes Al" : "Nefes Ver",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.cyanAccent,
              fontSize: 24,
              fontWeight: FontWeight.w300,
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    );
  }
}
