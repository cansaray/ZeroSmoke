import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A frameless, embedded top greeting message that drops down from above on app launch,
/// stays visible for 4.5 seconds, and then slides back up off-screen.
class DropDownGreetingBanner extends StatefulWidget {
  final String greetingText;
  final Duration displayDuration;
  final VoidCallback? onDismissed;

  const DropDownGreetingBanner({
    super.key,
    required this.greetingText,
    this.displayDuration = const Duration(milliseconds: 4500),
    this.onDismissed,
  });

  @override
  State<DropDownGreetingBanner> createState() => _DropDownGreetingBannerState();
}

class _DropDownGreetingBannerState extends State<DropDownGreetingBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dropController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();

    _dropController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.8), // Starts above screen
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _dropController,
        curve: Curves.easeOutBack, // Smooth natural drop effect
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _dropController,
        curve: Curves.easeIn,
      ),
    );

    _dropController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        widget.onDismissed?.call();
      }
    });

    // Trigger drop-down sequence on launch
    _triggerDropSequence();
  }

  void _triggerDropSequence() {
    _dismissTimer?.cancel();
    _dropController.forward(from: 0.0).then((_) {
      // Hold visible for displayDuration, then slide back up
      _dismissTimer = Timer(widget.displayDuration, () {
        if (mounted) {
          _dropController.reverse();
        }
      });
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _dropController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.greetingText.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: GestureDetector(
          onTap: () {
            if (_dropController.isCompleted) {
              _dismissTimer?.cancel();
              _dropController.reverse();
            } else if (_dropController.isDismissed) {
              _triggerDropSequence();
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              widget.greetingText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                shadows: <Shadow>[
                  Shadow(
                    color: Colors.black.withOpacity(0.8),
                    offset: const Offset(0, 1),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
