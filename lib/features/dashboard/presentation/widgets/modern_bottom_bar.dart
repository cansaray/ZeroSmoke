import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import 'glass_sphere_sos_button.dart';

class ModernBottomBar extends ConsumerWidget {
  final int selectedIndex;
  final Color primaryColor;
  final bool isMaster;
  final Animation<double>? hideAnimation;
  final ValueChanged<int>? onItemSelected;

  static const double _buttonSize = 64.0;

  const ModernBottomBar({
    super.key,
    required this.selectedIndex,
    this.primaryColor = AppThemeTokens.metallicGold,
    this.isMaster = false,
    this.hideAnimation,
    this.onItemSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double bottomPadding = MediaQuery.of(context).padding.bottom;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    final double horizontalMargin = (bottomPadding > 0 ? 12.0 : 8.0);
    final double bottomMargin = (bottomPadding > 0 ? bottomPadding : 6.0);
    const double dynamicHeight = 58.0;

    // Horizontally aligns the bottom boundary of the SOS button with the bottom boundary of nav icons
    final double sosBottomPosition = bottomMargin + 4.0;

    return SizedBox(
      height: dynamicHeight + bottomMargin + 14,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: <Widget>[
          // Bottom Bar Container - Fully Transparent & Borderless (Embedded into Wallpaper)
          Container(
            margin: EdgeInsets.fromLTRB(horizontalMargin, 0, horizontalMargin, bottomMargin),
            height: dynamicHeight,
            decoration: const BoxDecoration(
              color: Colors.transparent,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                _buildNavItem(ref, 0, Icons.grid_view_rounded, l10n.navPanel, selectedIndex, primaryColor, isMaster: isMaster),
                _buildNavItem(ref, 1, Icons.favorite_rounded, l10n.navHealth, selectedIndex, primaryColor, isMaster: isMaster),
                const SizedBox(width: _buttonSize), 
                _buildNavItem(ref, 2, Icons.insights_rounded, l10n.navStats, selectedIndex, primaryColor, isMaster: isMaster),
                _buildNavItem(ref, 3, Icons.military_tech_rounded, l10n.navAchievements, selectedIndex, primaryColor, isMaster: isMaster),
              ],
            ),
          ),
          Positioned(
            bottom: sosBottomPosition, 
            child: GlassSphereSOSButton(primaryColor: primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(WidgetRef ref, int index, IconData icon, String label, int selectedIndex, Color primaryColor, {bool isMaster = false}) {
    final bool isSelected = index == selectedIndex;
    return Expanded(
      child: _NavItemWithState(
        index: index,
        icon: icon,
        label: label,
        isSelected: isSelected,
        primaryColor: primaryColor,
        isMaster: isMaster,
        onTap: () {
          HapticFeedback.mediumImpact();
          ref.read(navigationIndexProvider.notifier).state = index;
          onItemSelected?.call(index);
        },
      ),
    );
  }
}

class _NavItemWithState extends StatefulWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color primaryColor;
  final bool isMaster;
  final VoidCallback onTap;

  const _NavItemWithState({
    required this.index,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.primaryColor,
    required this.isMaster,
    required this.onTap,
  });

  @override
  State<_NavItemWithState> createState() => _NavItemWithStateState();
}

class _NavItemWithStateState extends State<_NavItemWithState> {
  bool _isDown = false;

  @override
  Widget build(BuildContext context) {
    final Color activeIconColor = widget.isMaster ? AppThemeTokens.metallicGold : widget.primaryColor;

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isDown = true);
        HapticFeedback.mediumImpact();
      },
      onTapUp: (_) => setState(() => _isDown = false),
      onTapCancel: () => setState(() => _isDown = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isDown ? 0.85 : (widget.isSelected ? 1.05 : 1.0),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  widget.icon,
                  size: widget.isSelected ? 22 : 20,
                  color: widget.isSelected
                      ? activeIconColor
                      : Colors.white.withValues(alpha: 0.65),
                  shadows: widget.isSelected
                      ? <Shadow>[
                          Shadow(
                            color: activeIconColor.withValues(alpha: 0.60),
                            blurRadius: 10,
                          ),
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.50),
                            offset: const Offset(0, 2),
                            blurRadius: 6,
                          ),
                        ]
                      : <Shadow>[
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.60),
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: widget.isSelected
                          ? activeIconColor
                          : Colors.white.withValues(alpha: 0.75),
                      letterSpacing: 0.2,
                      shadows: <Shadow>[
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.70),
                          offset: const Offset(0, 1),
                          blurRadius: 3,
                        ),
                      ],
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
