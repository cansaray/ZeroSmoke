import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/sos_ui_provider.dart';
import 'glass_sphere_sos_button.dart';

class ModernBottomBar extends ConsumerWidget {
  final int selectedIndex;
  final Color primaryColor;
  final bool isMaster;
  final Animation<double> hideAnimation;

  static const double _buttonSize = 86.0;
  static const double _buttonRadius = _buttonSize / 2;

  const ModernBottomBar({
    super.key,
    required this.selectedIndex,
    required this.primaryColor,
    required this.isMaster,
    required this.hideAnimation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double pixelRatio = MediaQuery.of(context).devicePixelRatio;
    final double bottomPadding = MediaQuery.of(context).padding.bottom;
    final bool isSOSPressed = ref.watch(sosPressedProvider);
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    final double dynamicBlur = (isMaster ? 28.0 : 20.0).clamp(15.0, 35.0);
    final double horizontalMargin = (bottomPadding > 0 ? 20.0 : 12.0);
    final double bottomMargin = (bottomPadding > 0 ? bottomPadding + 10 : 32.0);
    final double dynamicHeight = (62 + (pixelRatio * 2)).clamp(66.0, 78.0);

    final double sosBottomPosition = bottomMargin + dynamicHeight - _buttonRadius;

    return SizeTransition(
      sizeFactor: hideAnimation,
      alignment: Alignment.topCenter,
      child: FadeTransition(
        opacity: hideAnimation,
        child: SizedBox(
          height: dynamicHeight + bottomMargin + 60,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                margin: EdgeInsets.fromLTRB(horizontalMargin, 0, horizontalMargin, bottomMargin),
                height: dynamicHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: dynamicBlur, sigmaY: dynamicBlur),
                    child: CustomPaint(
                      painter: GlassmorphismPainter(
                        primaryColor: primaryColor,
                        hasNotch: true,
                        isPressed: isSOSPressed,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: <Widget>[
                            _buildNavItem(ref, 0, Icons.dashboard_customize_rounded, l10n.navPanel, selectedIndex, primaryColor, isMaster: isMaster),
                            _buildNavItem(ref, 1, Icons.auto_awesome_motion_rounded, l10n.navHealth, selectedIndex, primaryColor, isMaster: isMaster),
                            const SizedBox(width: _buttonSize), 
                            _buildNavItem(ref, 3, Icons.workspace_premium_rounded, l10n.navAchievements, selectedIndex, primaryColor, isMaster: isMaster),
                            _buildNavItem(ref, 4, Icons.bar_chart_rounded, l10n.navStats, selectedIndex, primaryColor, isMaster: isMaster),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: sosBottomPosition, 
                child: GlassSphereSOSButton(primaryColor: primaryColor),
              ),
            ],
          ),
        ),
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
                  ? widget.primaryColor.withValues(alpha: 0.20)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isSelected
                    ? widget.primaryColor.withValues(alpha: 0.50)
                    : Colors.transparent,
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
                  : Colors.white.withValues(alpha: 0.45),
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
  void paint(Canvas canvas, Size size) {
    const double radius = 32;

    // Dynamic Border Shader linked to primaryColor and translucency
    final Paint borderPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Colors.white.withValues(alpha: 0.35),
          primaryColor.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.15),
          primaryColor.withValues(alpha: 0.35),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final Path path = Path();
    if (hasNotch) {
      final double centerX = size.width / 2;
      const double smoothCorner = 12.0;

      path.moveTo(0, radius);
      path.quadraticBezierTo(0, 0, radius, 0);
      path.lineTo(centerX - notchRadius - smoothCorner, 0);
      path.quadraticBezierTo(centerX - notchRadius, 0, centerX - notchRadius, smoothCorner * 0.2);
      
      // Notch
      path.arcToPoint(
        Offset(centerX + notchRadius, smoothCorner * 0.2),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      );
      
      path.quadraticBezierTo(centerX + notchRadius, 0, centerX + notchRadius + smoothCorner, 0);
      path.lineTo(size.width - radius, 0);
      path.quadraticBezierTo(size.width, 0, size.width, radius);
      path.lineTo(size.width, size.height - radius);
      path.quadraticBezierTo(size.width, size.height, size.width - radius, size.height);
      path.lineTo(radius, size.height);
      path.quadraticBezierTo(0, size.height, 0, size.height - radius);
      path.close();
    } else {
      path.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(radius)));
    }

    canvas.drawPath(path, borderPaint);

    if (hasNotch) {
      final Paint notchShadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      
      final Path notchShadowPath = Path();
      final double centerX = size.width / 2;
      notchShadowPath.moveTo(centerX - notchRadius, 0);
      notchShadowPath.arcToPoint(
        Offset(centerX + notchRadius, 0),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      );
      canvas.drawPath(notchShadowPath, notchShadowPaint);
    }

    if (isPressed && hasNotch) {
      final Paint shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 10);
      canvas.drawPath(path, shadowPaint);
    }

    final Paint fillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final math.Random random = math.Random(42);
    final Paint noisePaint = Paint()..style = PaintingStyle.fill;
    canvas.save();
    canvas.clipPath(path);
    for (int i = 0; i < 300; i++) {
      noisePaint.color = Colors.white.withValues(alpha: random.nextDouble() * 0.04);
      canvas.drawRect(Rect.fromLTWH(random.nextDouble() * size.width, random.nextDouble() * size.height, 1, 1), noisePaint);
    }
    canvas.restore();

    final Paint glarePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.5, -0.5),
        colors: <Color>[
          Colors.white.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..blendMode = BlendMode.overlay;
    canvas.drawPath(path, glarePaint);
  }

  @override
  bool shouldRepaint(covariant GlassmorphismPainter oldDelegate) =>
      oldDelegate.isPressed != isPressed ||
      oldDelegate.notchRadius != notchRadius ||
      oldDelegate.primaryColor != primaryColor;
}
