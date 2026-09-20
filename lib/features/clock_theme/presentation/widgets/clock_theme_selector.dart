import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/models/clock_theme_type.dart';
import '../providers/clock_theme_provider.dart';
import 'painters/breathing_pulse_painter.dart';
import 'painters/neon_comet_painter.dart';
import 'painters/sci_fi_minimal_painter.dart';
import 'painters/tactical_dash_painter.dart';

/// Shows a bottom sheet modal for choosing the active clock theme.
Future<void> showClockThemeBottomSheet(BuildContext context, WidgetRef ref) async {
  HapticFeedback.mediumImpact();
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0B0E14).withOpacity(0.85),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withOpacity(0.12),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Drag Handle
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Header Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Icon(
                              Icons.blur_circular,
                              size: 22,
                              color: Color(0xFF00E5FF),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "SAYAÇ TEMASI",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white54,
                            size: 22,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            Navigator.pop(sheetContext);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Selector
                    const Flexible(
                      child: SingleChildScrollView(
                        physics: BouncingScrollPhysics(),
                        child: ClockThemeSelector(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// UI component for settings screens that allows users to preview and select
/// from the 4 dynamic clock themes.
class ClockThemeSelector extends ConsumerWidget {
  final ClockThemeProvider? provider;
  final bool showAsGrid;

  const ClockThemeSelector({
    super.key,
    this.provider,
    this.showAsGrid = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ClockThemeProvider activeProvider = provider ?? ref.watch(clockThemeProvider);
    final currentTheme = activeProvider.currentTheme;

    if (showAsGrid) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: 12.0,
          mainAxisSpacing: 12.0,
        ),
        itemCount: ClockThemeType.values.length,
        itemBuilder: (context, index) {
          final theme = ClockThemeType.values[index];
          return _ClockThemeCard(
            theme: theme,
            isSelected: theme == currentTheme,
            onTap: () {
              HapticFeedback.selectionClick();
              activeProvider.setTheme(theme);
            },
          );
        },
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: ClockThemeType.values.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12.0),
      itemBuilder: (context, index) {
        final theme = ClockThemeType.values[index];
        return _ClockThemeCard(
          theme: theme,
          isSelected: theme == currentTheme,
          onTap: () {
            HapticFeedback.selectionClick();
            activeProvider.setTheme(theme);
          },
        );
      },
    );
  }
}

/// A styled selectable card with a live mini clock theme preview.
class _ClockThemeCard extends StatelessWidget {
  final ClockThemeType theme;
  final bool isSelected;
  final VoidCallback onTap;

  const _ClockThemeCard({
    required this.theme,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = theme.primaryColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withOpacity(0.12)
              : const Color(0xFF1E293B).withOpacity(0.6),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : Colors.white.withOpacity(0.1),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? <BoxShadow>[
                  BoxShadow(
                    color: primaryColor.withOpacity(0.25),
                    blurRadius: 12.0,
                    spreadRadius: 1.0,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: <Widget>[
            // 1. Live Mini Canvas Clock Theme Preview
            Container(
              width: 58.0,
              height: 58.0,
              padding: const EdgeInsets.all(4.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.4),
                border: Border.all(
                  color: primaryColor.withOpacity(0.3),
                ),
              ),
              child: CustomPaint(
                size: const Size(50.0, 50.0),
                painter: _buildMiniPainter(theme),
              ),
            ),
            const SizedBox(width: 14.0),

            // 2. Title & Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        theme.iconData,
                        size: 18.0,
                        color: isSelected ? primaryColor : Colors.white70,
                      ),
                      const SizedBox(width: 6.0),
                      Text(
                        theme.displayName,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 15.0,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    theme.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12.0,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),

            // 3. Radio / Active Selection Indicator
            Container(
              width: 24.0,
              height: 24.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? primaryColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? primaryColor : Colors.white38,
                  width: 2.0,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 16.0,
                      color: Colors.black,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a static/sample mini version of the corresponding painter for card previews.
  CustomPainter _buildMiniPainter(ClockThemeType theme) {
    const sampleHours = 0.65;
    const sampleMins = 0.45;
    const sampleSecs = 0.80;

    switch (theme) {
      case ClockThemeType.neonComet:
        return NeonCometPainter(
          hoursProgress: sampleHours,
          minutesProgress: sampleMins,
          secondsProgress: sampleSecs,
        );
      case ClockThemeType.tacticalDash:
        return TacticalDashPainter(
          hoursProgress: sampleHours,
          minutesProgress: sampleMins,
          secondsProgress: sampleSecs,
        );
      case ClockThemeType.sciFiMinimal:
        return SciFiMinimalPainter(
          hoursProgress: sampleHours,
          minutesProgress: sampleMins,
          secondsProgress: sampleSecs,
        );
      case ClockThemeType.breathingPulse:
        return BreathingPulsePainter(
          pulseValue: 0.5,
          hoursProgress: sampleHours,
          minutesProgress: sampleMins,
          secondsProgress: sampleSecs,
        );
    }
  }
}
