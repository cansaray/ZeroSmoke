import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../l10n/app_localizations.dart';
import 'glass_sphere_sos_button.dart';

class ModernBottomBar extends ConsumerWidget {
  final int selectedIndex;
  final Animation<double>? hideAnimation;
  final ValueChanged<int>? onItemSelected;
  final Color? primaryColor;
  final bool isMaster;

  const ModernBottomBar({
    super.key,
    required this.selectedIndex,
    this.hideAnimation,
    this.onItemSelected,
    this.primaryColor,
    this.isMaster = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final DayCycleTheme dayCycleTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final Color activeAccentColor = primaryColor ?? dayCycleTheme.accentColor;
    final Color inactiveColor = dayCycleTheme.textSecondary.withValues(alpha: 0.65);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: SizedBox(
          height: 72,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: <Widget>[
              // Floating Glassmorphic Island Bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: <Widget>[
                          // Left Items (Panel & Sağlık)
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: <Widget>[
                                _NavItemWidget(
                                  index: 0,
                                  icon: Icons.grid_view_rounded,
                                  label: l10n.navPanel,
                                  isSelected: selectedIndex == 0,
                                  accentColor: activeAccentColor,
                                  inactiveColor: inactiveColor,
                                  onTap: () => _onSelect(ref, 0),
                                ),
                                _NavItemWidget(
                                  index: 1,
                                  icon: Icons.favorite_rounded,
                                  label: l10n.navHealth,
                                  isSelected: selectedIndex == 1,
                                  accentColor: activeAccentColor,
                                  inactiveColor: inactiveColor,
                                  onTap: () => _onSelect(ref, 1),
                                ),
                              ],
                            ),
                          ),

                          // Center Notched Space for Floating SOS Button
                          const SizedBox(width: 68),

                          // Right Items (İstatistik & Başarı)
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: <Widget>[
                                _NavItemWidget(
                                  index: 2,
                                  icon: Icons.insights_rounded,
                                  label: l10n.navStats,
                                  isSelected: selectedIndex == 2,
                                  accentColor: activeAccentColor,
                                  inactiveColor: inactiveColor,
                                  onTap: () => _onSelect(ref, 2),
                                ),
                                _NavItemWidget(
                                  index: 3,
                                  icon: Icons.emoji_events_rounded,
                                  label: l10n.navAchievements,
                                  isSelected: selectedIndex == 3,
                                  accentColor: activeAccentColor,
                                  inactiveColor: inactiveColor,
                                  onTap: () => _onSelect(ref, 3),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Centered Floating SOS Button with Coral/Red Pulse Glow
              const Positioned(
                top: -8,
                child: GlassSphereSOSButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSelect(WidgetRef ref, int index) {
    HapticFeedback.mediumImpact();
    ref.read(navigationIndexProvider.notifier).state = index;
    onItemSelected?.call(index);
  }
}

class _NavItemWidget extends StatefulWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color accentColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItemWidget({
    required this.index,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.accentColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  State<_NavItemWidget> createState() => _NavItemWidgetState();
}

class _NavItemWidgetState extends State<_NavItemWidget> {
  bool _isDown = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isDown = true);
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) => setState(() => _isDown = false),
      onTapCancel: () => setState(() => _isDown = false),
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isDown ? 0.88 : (widget.isSelected ? 1.05 : 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              widget.icon,
              size: widget.isSelected ? 22 : 20,
              color: widget.isSelected ? widget.accentColor : widget.inactiveColor,
              shadows: widget.isSelected
                  ? <Shadow>[
                      Shadow(
                        color: widget.accentColor.withValues(alpha: 0.65),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w600,
                color: widget.isSelected ? widget.accentColor : widget.inactiveColor,
                letterSpacing: 0.2,
              ),
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),

            // Sleek mini capsule indicator under selected tab
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: widget.isSelected ? 12 : 0,
              height: 3.5,
              decoration: BoxDecoration(
                color: widget.isSelected ? widget.accentColor : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
                boxShadow: widget.isSelected
                    ? <BoxShadow>[
                        BoxShadow(
                          color: widget.accentColor.withValues(alpha: 0.80),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
