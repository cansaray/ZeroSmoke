import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/navigation/navigation_provider.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';
import 'package:zero_smoke/core/theme/new_year_theme_provider.dart';

import 'glass_sphere_sos_button.dart';

/// Floating glassmorphism bottom navigation bar with center SOS button.
/// Features a festive Midnight Gold New Year theme during Dec 31 – Jan 2
/// and a smooth 160ms highlight handoff so tab selection animations are clearly visible.
class DashboardBottomBar extends ConsumerStatefulWidget {
  final Color activeColor;

  const DashboardBottomBar({
    super.key,
    required this.activeColor,
  });

  @override
  ConsumerState<DashboardBottomBar> createState() => _DashboardBottomBarState();
}

class _DashboardBottomBarState extends ConsumerState<DashboardBottomBar> {
  int? _pendingIndex;
  Timer? _navDelayTimer;

  @override
  void dispose() {
    _navDelayTimer?.cancel();
    super.dispose();
  }

  void _selectTab(int targetIndex) {
    HapticFeedback.lightImpact();
    final int currentIndex = ref.read(navigationIndexProvider);
    if (currentIndex == targetIndex) return;

    // Show the glowing pill animation on the tapped tab first, then switch page smoothly
    setState(() => _pendingIndex = targetIndex);
    _navDelayTimer?.cancel();
    _navDelayTimer = Timer(const Duration(milliseconds: 165), () {
      if (!mounted) return;
      ref.read(navigationIndexProvider.notifier).state = targetIndex;
      setState(() => _pendingIndex = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final int navIndex = _pendingIndex ?? ref.watch(navigationIndexProvider);
    final bool isTr = ref.watch(localeProvider).languageCode == 'tr';
    ref.watch(newYearThemeModeProvider);
    final bool isNewYear = NewYear2027Service.isNewYearWindow();
    final Color effectiveAccent = isNewYear ? NewYear2027Service.champagneGold : widget.activeColor;

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              gradient: isNewYear
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        const Color(0xFF1A1E2E).withValues(alpha: 0.92),
                        const Color(0xFF0E1320).withValues(alpha: 0.94),
                      ],
                    )
                  : null,
              color: isNewYear ? null : const Color(0xFF131B26).withValues(alpha: 0.88),
              border: Border.all(
                color: isNewYear
                    ? NewYear2027Service.champagneGold.withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.12),
                width: isNewYear ? 1.2 : 1.0,
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: isNewYear
                      ? NewYear2027Service.champagneGold.withValues(alpha: 0.16)
                      : Colors.black.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _BottomNavItem(
                  icon: Icons.space_dashboard_outlined,
                  activeIcon: Icons.space_dashboard_rounded,
                  label: isTr ? 'Ana Sayfa' : 'Home',
                  activeColor: effectiveAccent,
                  isSelected: navIndex == 0,
                  onTap: () => _selectTab(0),
                ),
                _BottomNavItem(
                  icon: Icons.favorite_outline_rounded,
                  activeIcon: Icons.favorite_rounded,
                  label: isTr ? 'Sağlık' : 'Health',
                  activeColor: effectiveAccent,
                  isSelected: navIndex == 1,
                  onTap: () => _selectTab(1),
                ),
                SizedBox(
                  width: 60,
                  height: 60,
                  child: TickerMode(
                    enabled: ref.watch(navigationIndexProvider) == 0,
                    child: const FittedBox(
                      child: GlassSphereSOSButton(),
                    ),
                  ),
                ),
                _BottomNavItem(
                  icon: Icons.bar_chart_outlined,
                  activeIcon: Icons.bar_chart_rounded,
                  label: isTr ? 'Analiz' : 'Stats',
                  activeColor: effectiveAccent,
                  isSelected: navIndex == 2,
                  onTap: () => _selectTab(2),
                ),
                _BottomNavItem(
                  icon: Icons.emoji_events_outlined,
                  activeIcon: Icons.emoji_events_rounded,
                  label: isTr ? 'Ödüller' : 'Awards',
                  activeColor: effectiveAccent,
                  isSelected: navIndex == 3,
                  onTap: () => _selectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color activeColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.activeColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: isSelected ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? activeColor.withValues(alpha: 0.48)
                    : Colors.transparent,
              ),
              boxShadow: isSelected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: activeColor.withValues(alpha: 0.28),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? activeColor : Colors.white.withValues(alpha: 0.72),
                  size: 20,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? activeColor : Colors.white.withValues(alpha: 0.62),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
