import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/navigation/navigation_provider.dart';

import 'glass_sphere_sos_button.dart';

/// Floating glassmorphism bottom navigation bar with center SOS button.
/// Uses Expanded items + FittedBox labels to prevent horizontal overflows on all screen widths.
class DashboardBottomBar extends ConsumerWidget {
  final Color activeColor;

  const DashboardBottomBar({
    super.key,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int navIndex = ref.watch(navigationIndexProvider);
    final bool isTr = ref.watch(localeProvider).languageCode == 'tr';

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF131B26).withValues(alpha: 0.88),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 18,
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
                  activeColor: activeColor,
                  isSelected: navIndex == 0,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(navigationIndexProvider.notifier).state = 0;
                  },
                ),
                _BottomNavItem(
                  icon: Icons.favorite_outline_rounded,
                  activeIcon: Icons.favorite_rounded,
                  label: isTr ? 'Sağlık' : 'Health',
                  activeColor: activeColor,
                  isSelected: navIndex == 1,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(navigationIndexProvider.notifier).state = 1;
                  },
                ),
                SizedBox(
                  width: 60,
                  height: 60,
                  child: TickerMode(
                    enabled: navIndex == 0,
                    child: const FittedBox(
                      child: GlassSphereSOSButton(),
                    ),
                  ),
                ),
                _BottomNavItem(
                  icon: Icons.bar_chart_outlined,
                  activeIcon: Icons.bar_chart_rounded,
                  label: isTr ? 'Analiz' : 'Stats',
                  activeColor: activeColor,
                  isSelected: navIndex == 2,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(navigationIndexProvider.notifier).state = 2;
                  },
                ),
                _BottomNavItem(
                  icon: Icons.emoji_events_outlined,
                  activeIcon: Icons.emoji_events_rounded,
                  label: isTr ? 'Ödüller' : 'Awards',
                  activeColor: activeColor,
                  isSelected: navIndex == 3,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(navigationIndexProvider.notifier).state = 3;
                  },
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
          scale: isSelected ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? activeColor.withValues(alpha: 0.42)
                    : Colors.transparent,
              ),
              boxShadow: isSelected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: activeColor.withValues(alpha: 0.24),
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
