import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/services/sensory_manager.dart';
import '../../../achievements/domain/models/achievement_model.dart';

class MedalCeremonyOverlay extends StatefulWidget {
  final Achievement medal;
  final DateTime quitDate;
  final VoidCallback onAccept;

  const MedalCeremonyOverlay({
    super.key,
    required this.medal,
    required this.quitDate,
    required this.onAccept,
  });

  @override
  State<MedalCeremonyOverlay> createState() => _MedalCeremonyOverlayState();
}

class _MedalCeremonyOverlayState extends State<MedalCeremonyOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleFlip() {
    if (_isFlipped) return;
    SensoryManager.instance.playCardFlipOrUnlock();
    setState(() {
      _isFlipped = true;
    });
    _controller.forward();
  }

  String _formatUnlockDate(DateTime quitDate, int days) {
    final DateTime unlockDate = quitDate.add(Duration(days: days));
    return "${unlockDate.day.toString().padLeft(2, '0')}.${unlockDate.month.toString().padLeft(2, '0')}.${unlockDate.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      height: 280,
      color: Colors.transparent,
      alignment: Alignment.center,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (BuildContext context, Widget? child) {
          final double angle = _animation.value * pi;
          final bool isBackFacing = angle < pi / 2;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: isBackFacing
                ? _buildBackSide()
                : Transform(
                    transform: Matrix4.identity()..rotateY(pi),
                    alignment: Alignment.center,
                    child: _buildFrontSide(),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildBackSide() {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Floating Gold Badge Icon with Glow
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF9F1C).withValues(alpha: 0.12),
              border: Border.all(color: const Color(0xFFFF9F1C).withValues(alpha: 0.35), width: 1.0),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFFFF9F1C).withValues(alpha: 0.25),
                  blurRadius: 16,
                ),
              ],
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 32,
              color: Color(0xFFFF9F1C),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "YENİ MADALYA!",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: const Color(0xFFFF9F1C),
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.medal.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "Kazanıldı: ${_formatUnlockDate(widget.quitDate, widget.medal.requiredDays)}",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          // Compact Glassmorphism Outlined Flip Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: const Color(0xFFFF9F1C),
              side: BorderSide(
                color: const Color(0xFFFF9F1C).withValues(alpha: 0.5),
                width: 1.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: _handleFlip,
            icon: const Icon(Icons.flip_rounded, size: 15, color: Color(0xFFFF9F1C)),
            label: Text(
              "MADALYAYI ÇEVİR",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFFF9F1C),
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontSide() {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Floating 3D Medal Asset with radial glow
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.35),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Image.asset(
              widget.medal.assetPath,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.medal.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.medal.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: Colors.white70,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          // Compact Glassmorphism Outlined Accept Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: const Color(0xFF00D4FF),
              side: BorderSide(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.5),
                width: 1.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              widget.onAccept();
            },
            icon: const Icon(Icons.check_circle_rounded, size: 15, color: Color(0xFF00D4FF)),
            label: Text(
              "KABUL ET / DEVAM",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF00D4FF),
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
