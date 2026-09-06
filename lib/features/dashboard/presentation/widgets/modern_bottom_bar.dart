import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  static const double _buttonSize = 86.0;
  static const double _buttonRadius = _buttonSize / 2;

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

    final double horizontalMargin = (bottomPadding > 0 ? 16.0 : 12.0);
    final double bottomMargin = (bottomPadding > 0 ? bottomPadding + 6 : 24.0);
    const double dynamicHeight = 68.0;

    final double sosBottomPosition = bottomMargin + dynamicHeight - _buttonRadius;

    return SizedBox(
      height: dynamicHeight + bottomMargin + 50,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            margin: EdgeInsets.fromLTRB(horizontalMargin, 0, horizontalMargin, bottomMargin),
            height: dynamicHeight,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.45),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white.withOpacity(0.18),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                _buildNavItem(ref, 0, Icons.grid_view_rounded, l10n.navPanel, selectedIndex, primaryColor, isMaster: isMaster),
                _buildNavItem(ref, 1, Icons.favorite_rounded, l10n.navHealth, selectedIndex, primaryColor, isMaster: isMaster),
                const SizedBox(width: _buttonSize), 
                _buildNavItem(ref, 3, Icons.military_tech_rounded, l10n.navAchievements, selectedIndex, primaryColor, isMaster: isMaster),
                _buildNavItem(ref, 4, Icons.insights_rounded, l10n.navStats, selectedIndex, primaryColor, isMaster: isMaster),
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
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isDown = true);
        HapticFeedback.mediumImpact();
      },
      onTapUp: (_) => setState(() => _isDown = false),
      onTapCancel: () => setState(() => _isDown = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isDown ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? widget.primaryColor.withValues(alpha: 0.25)
                  : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isSelected
                    ? widget.primaryColor.withValues(alpha: 0.60)
                    : Colors.white.withOpacity(0.12),
              ),
              boxShadow: widget.isSelected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: widget.primaryColor.withValues(alpha: 0.35),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              widget.icon,
              size: widget.isSelected ? 25 : 22,
              color: widget.isSelected
                  ? Colors.white
                  : Colors.white.withOpacity(0.70),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassmorphismPainter extends CustomPainter {
  final Color primaryColor;
  final bool hasNotch;
  final double notchRadius;
  final bool isPressed;

  GlassmorphismPainter({
    required this.primaryColor,
    this.hasNotch = false,
    this.notchRadius = 43,
    this.isPressed = false,
  });

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(covariant GlassmorphismPainter oldDelegate) => false;
}
