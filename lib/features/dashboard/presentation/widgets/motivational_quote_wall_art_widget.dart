import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/motivation_service.dart';

class MotivationalQuoteWallArtWidget extends StatefulWidget {
  final Color accentColor;
  final VoidCallback onClose;

  const MotivationalQuoteWallArtWidget({
    super.key,
    required this.accentColor,
    required this.onClose,
  });

  @override
  State<MotivationalQuoteWallArtWidget> createState() =>
      _MotivationalQuoteWallArtWidgetState();
}

class _MotivationalQuoteWallArtWidgetState
    extends State<MotivationalQuoteWallArtWidget> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = math.Random().nextInt(50);
  }

  void _nextRandomQuote() {
    HapticFeedback.lightImpact();
    setState(() {
      _currentIndex = math.Random().nextInt(100);
    });
  }

  @override
  Widget build(BuildContext context) {
    final String langCode = Localizations.localeOf(context).languageCode;
    final List<MotivationItem> items = MotivationService.getAllItems(langCode);
    final MotivationItem item = items.isNotEmpty
        ? items[_currentIndex % items.length]
        : MotivationService.getDailyMotivation(langCode);

    return GestureDetector(
      onTap: _nextRandomQuote,
      child: Center(
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F141C).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: widget.accentColor.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: widget.accentColor.withValues(alpha: 0.18),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: widget.accentColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.title.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: widget.accentColor,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "“${item.content}”",
                textAlign: TextAlign.center,
                style: GoogleFonts.cinzel(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.5,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "— ${item.title}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
