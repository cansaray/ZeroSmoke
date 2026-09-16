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
      width: 268,
      height: 268,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117).withOpacity(0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.amberAccent.withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.amberAccent.withOpacity(0.20),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amberAccent.withOpacity(0.12),
              border: Border.all(color: Colors.amberAccent.withOpacity(0.4)),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 28,
              color: Colors.amberAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "YENİ MADALYA!",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.amberAccent,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.medal.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "Kazanıldı: ${_formatUnlockDate(widget.quitDate, widget.medal.requiredDays)}",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9,
              color: Colors.white60,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: Colors.black,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: _handleFlip,
              icon: const Icon(Icons.flip_rounded, size: 16),
              label: Text(
                "MADALYAYI ÇEVİR",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontSide() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117).withOpacity(0.90),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF00D4FF).withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF00D4FF).withOpacity(0.20),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withOpacity(0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Image.asset(
                widget.medal.assetPath,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.medal.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 16,
              fontWeight: FontWeight.w800,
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
              fontSize: 9,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4FF),
                foregroundColor: Colors.black,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                widget.onAccept();
              },
              icon: const Icon(Icons.check_circle_rounded, size: 16),
              label: Text(
                "KABUL ET / DEVAM",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
