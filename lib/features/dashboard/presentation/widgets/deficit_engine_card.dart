import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/widgets/dynamic_background_wrapper.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

class DeficitEngineCard extends StatefulWidget {
  final double amount;

  const DeficitEngineCard({super.key, required this.amount});

  @override
  State<DeficitEngineCard> createState() => _DeficitEngineCardState();
}

class _DeficitEngineCardState extends State<DeficitEngineCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: widget.amount).animate(
      CurvedAnimation(parent: _controller, curve: Curves.fastOutSlowIn),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(DeficitEngineCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amount != widget.amount) {
      _animation = Tween<double>(begin: oldWidget.amount, end: widget.amount).animate(
        CurvedAnimation(parent: _controller, curve: Curves.fastOutSlowIn),
      );
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    const Color lossColor = Color(0xFFEF4444);

    final backgroundScope = DynamicBackgroundScope.of(context);
    final bool isLight = backgroundScope?.isLight ?? (DateTime.now().hour >= 6 && DateTime.now().hour < 18);
    final Color textColor = isLight ? const Color(0xFF1A1A1A) : Colors.white;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isLight ? Colors.black.withOpacity(0.20) : Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isLight ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isLight ? 0.20 : 0.15),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
            gradient: LinearGradient(
              colors: [
                lossColor.withOpacity(0.18),
                lossColor.withOpacity(0.06),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: lossColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.trending_down_rounded, color: lossColor, size: 16),
              ),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.deficitTitle.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    color: lossColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    shadows: [const Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 1))],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedBuilder(
                animation: _animation,
                builder: (BuildContext context, Widget? child) {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "₺${_animation.value.toStringAsFixed(0)}",
                      style: GoogleFonts.plusJakartaSans(
                        color: textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        shadows: [const Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 1))],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
