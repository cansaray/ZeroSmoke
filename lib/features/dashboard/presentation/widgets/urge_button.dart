import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/providers/haptic_provider.dart';
import '../providers/sos_ui_provider.dart';
import '../providers/stats_provider.dart';
import 'urge_log_dialog.dart';
import '../providers/breathing_provider.dart';

class UrgeButton extends ConsumerStatefulWidget {
  final bool isLarge;
  const UrgeButton({super.key, this.isLarge = false});

  @override
  ConsumerState<UrgeButton> createState() => _UrgeButtonState();
}

class _UrgeButtonState extends ConsumerState<UrgeButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isCrisis = ref.watch(isCrisisDayProvider);
    final haptics = ref.read(hapticProvider);

    if (isCrisis && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!isCrisis && _pulseController.isAnimating) {
      _pulseController.stop();
    }

    final Widget sosContent = Text(
      "SOS",
      style: theme.textTheme.labelLarge?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w900,
        fontSize: 16,
        letterSpacing: 1.5,
        shadows: const [
          Shadow(
            color: Colors.black54,
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
    );

    // Shrunk by 10% (63 and 50)
    final double baseSize = widget.isLarge ? 63 : 50;

    return GestureDetector(
      onLongPress: () {
        haptics.heavy();
        ref.read(breathingProvider.notifier).startExercise();
      },
      onTapDown: (_) {
        setState(() => _isPressed = true);
        ref.read(sosPressedProvider.notifier).state = true;
        haptics.heavy();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        ref.read(sosPressedProvider.notifier).state = false;
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        ref.read(sosPressedProvider.notifier).state = false;
      },
      onTap: () async {
        ref.read(audioServiceProvider).playCrisisSound();
        
        if (isCrisis) {
          await haptics.rhythmicPulse(120); 
        } else {
          await haptics.success();
        }
        
        if (!context.mounted) return;
        _showUrgeDialog(context);
      },
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (BuildContext context, Widget? child) {
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: <Widget>[
              if (isCrisis) ...<Widget>[
                _buildPulseRing(baseSize, 4, 0.4),
                _buildPulseRing(baseSize, 8, 0.2),
              ],
              
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOutCubic,
                width: _isPressed ? baseSize - 4 : baseSize,
                height: _isPressed ? baseSize - 4 : baseSize,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                ),
                child: Center(
                  child: sosContent,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPulseRing(double baseSize, double extraRadius, double maxOpacity) {
    return Container(
      width: baseSize + (extraRadius * 5 * _pulseController.value),
      height: baseSize + (extraRadius * 5 * _pulseController.value),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.red.withValues(alpha: maxOpacity * (1 - _pulseController.value)),
          width: 2,
        ),
      ),
    );
  }

  void _showUrgeDialog(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
          return const UrgeLogDialog();
        },
        transitionsBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
          final CurvedAnimation curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 1.0), // Full screen slide up from bottom
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: child,
          );
        },
      ),
    );
  }
}
