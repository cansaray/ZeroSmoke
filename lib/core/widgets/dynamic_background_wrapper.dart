import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../features/settings/presentation/providers/slogan_settings_provider.dart';

/// Scope providing dynamic HSL background luminance and colors to descendant UI components.
class DynamicBackgroundScope extends InheritedWidget {
  final bool isLight;
  final Color primaryColor;
  final List<Color> gradientColors;

  const DynamicBackgroundScope({
    super.key,
    required this.isLight,
    required this.primaryColor,
    required this.gradientColors,
    required super.child,
  });

  static DynamicBackgroundScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DynamicBackgroundScope>();
  }

  @override
  bool updateShouldNotify(DynamicBackgroundScope oldWidget) {
    return oldWidget.isLight != isLight || oldWidget.primaryColor != primaryColor;
  }
}

/// A global wrapper widget that provides a dynamic time-based HSL gradient background,
/// a vignette overlay, a dynamic top slogan container with luminance-based text contrast, and a Z-Index Stack layout.
class DynamicBackgroundWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const DynamicBackgroundWrapper({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<DynamicBackgroundWrapper> createState() => _DynamicBackgroundWrapperState();
}

class _DynamicBackgroundWrapperState extends ConsumerState<DynamicBackgroundWrapper> {
  late double _hueShift;
  late List<Color> _gradientColors;
  late Color _primaryColor;

  String _sloganText = "Her temiz nefes, özgürlüğe atılan bir adımdır.";
  String _fontFamily = "Plus Jakarta Sans";
  double _fontSize = 13.5;
  FontWeight _fontWeight = FontWeight.w700;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _hueShift = (random.nextDouble() * 30.0) - 15.0; // [-15.0, +15.0]
    _updateGradientColors();
    _loadSloganConfig();
  }

  void _updateGradientColors() {
    final int hour = DateTime.now().hour;
    List<HSLColor> baseHslColors;

    if (hour >= 6 && hour < 12) {
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 198.0, 0.82, 0.45), // Light blue
        const HSLColor.fromAHSL(1.0, 48.0, 0.92, 0.48),  // Yellow
        const HSLColor.fromAHSL(1.0, 24.0, 0.92, 0.42),  // Orange
      ];
    } else if (hour >= 12 && hour < 18) {
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 142.0, 0.75, 0.35), // Green
        const HSLColor.fromAHSL(1.0, 175.0, 0.80, 0.38), // Turquoise
        const HSLColor.fromAHSL(1.0, 162.0, 0.70, 0.28), // Deep Green-Turquoise
      ];
    } else {
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 228.0, 0.65, 0.16), // Dark navy
        const HSLColor.fromAHSL(1.0, 272.0, 0.58, 0.18), // Purple
        const HSLColor.fromAHSL(1.0, 220.0, 0.22, 0.12), // Dark grey
      ];
    }

    _gradientColors = baseHslColors.map((hsl) {
      final shiftedHue = (hsl.hue + _hueShift + 360.0) % 360.0;
      return hsl.withHue(shiftedHue).toColor();
    }).toList();

    _primaryColor = _gradientColors.first;
  }

  Future<void> _loadSloganConfig() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/slogan_config.json');
      final Map<String, dynamic> data = json.decode(jsonString) as Map<String, dynamic>;

      final Map<String, dynamic> sloganData = data.containsKey('slogan') && data['slogan'] is Map<String, dynamic>
          ? data['slogan'] as Map<String, dynamic>
          : data;

      if (mounted) {
        setState(() {
          if (sloganData['text'] != null) {
            _sloganText = sloganData['text'].toString();
          }
          if (sloganData['fontFamily'] != null) {
            _fontFamily = sloganData['fontFamily'].toString();
          }
          if (sloganData['fontSize'] != null) {
            _fontSize = (sloganData['fontSize'] as num).toDouble();
          }
          if (sloganData['fontWeight'] != null) {
            _fontWeight = _parseFontWeight(sloganData['fontWeight']);
          }
        });
      }
    } catch (_) {
      // Fallback already set
    }
  }

  FontWeight _parseFontWeight(dynamic weight) {
    if (weight is int) {
      switch (weight) {
        case 100: return FontWeight.w100;
        case 200: return FontWeight.w200;
        case 300: return FontWeight.w300;
        case 400: return FontWeight.w400;
        case 500: return FontWeight.w500;
        case 600: return FontWeight.w600;
        case 700: return FontWeight.w700;
        case 800: return FontWeight.w800;
        case 900: return FontWeight.w900;
        default: return FontWeight.w700;
      }
    }
    final String str = weight?.toString().toLowerCase() ?? '';
    if (str.contains('100') || str.contains('thin')) return FontWeight.w100;
    if (str.contains('200') || str.contains('extralight')) return FontWeight.w200;
    if (str.contains('300') || str.contains('light')) return FontWeight.w300;
    if (str.contains('400') || str.contains('normal') || str.contains('regular')) return FontWeight.w400;
    if (str.contains('500') || str.contains('medium')) return FontWeight.w500;
    if (str.contains('600') || str.contains('semibold')) return FontWeight.w600;
    if (str.contains('700') || str.contains('bold')) return FontWeight.w700;
    if (str.contains('800') || str.contains('extrabold')) return FontWeight.w800;
    if (str.contains('900') || str.contains('black')) return FontWeight.w900;
    return FontWeight.w700;
  }

  TextStyle _getSloganTextStyle(Color color) {
    try {
      return GoogleFonts.getFont(
        _fontFamily,
        fontSize: _fontSize,
        fontWeight: _fontWeight,
        color: color,
        letterSpacing: 0.4,
        shadows: const [Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 1))],
      );
    } catch (_) {
      return TextStyle(
        fontFamily: _fontFamily,
        fontSize: _fontSize,
        fontWeight: _fontWeight,
        color: color,
        letterSpacing: 0.4,
        shadows: const [Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 1))],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSloganEnabled = ref.watch(sloganSettingsProvider).isSloganEnabled;

    final double luminance = _primaryColor.computeLuminance();
    final bool isLight = luminance > 0.5;
    final Color sloganTextColor = isLight ? const Color(0xFF1A1A1A) : Colors.white;
    final Color bannerBg = isLight ? Colors.white.withOpacity(0.35) : Colors.black.withOpacity(0.30);
    final Color bannerBorder = isLight ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.20);

    return DynamicBackgroundScope(
      isLight: isLight,
      primaryColor: _primaryColor,
      gradientColors: _gradientColors,
      child: Stack(
        children: [
          // Z-Index 0: The dynamic gradient background
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _gradientColors,
                ),
              ),
            ),
          ),

          // Suggestion 4: Vignette Gradient Overlay (Pointer-ignoring)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.15,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(isLight ? 0.30 : 0.45),
                    ],
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Z-Index 1: The dynamic slogan container at the top (if enabled)
          if (isSloganEnabled)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: bannerBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: bannerBorder,
                            width: 0.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: sloganTextColor.withOpacity(0.85),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _sloganText,
                                textAlign: TextAlign.center,
                                style: _getSloganTextStyle(sloganTextColor),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Z-Index 2: The scrollable content
          Positioned.fill(
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
