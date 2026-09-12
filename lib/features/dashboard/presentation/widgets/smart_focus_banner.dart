import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/features/dashboard/domain/motivation_service.dart';

/// Dashboard Greeting Header ("İyi Günler, [Kadir]") - Static & Time-based
class DashboardGreetingHeader extends ConsumerWidget {
  const DashboardGreetingHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final String? rawName = user?.displayName;
    final String userName = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName.trim().split(' ').first
        : "Kadir";

    final now = DateTime.now();
    final int currentHour = now.hour;
    
    String greetingText;
    if (currentHour >= 5 && currentHour < 12) {
      greetingText = "Günaydın, $userName";
    } else if (currentHour >= 12 && currentHour < 18) {
      greetingText = "İyi Günler, $userName";
    } else if (currentHour >= 18 && currentHour < 23) {
      greetingText = "İyi Akşamlar, $userName";
    } else {
      greetingText = "İyi Geceler, $userName";
    }

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Center(
        child: Text(
          greetingText,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: dayCycleTheme.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

/// Frameless Slogan Manifesto Card (SmartFocusBanner) - Wall Writing / Graffiti Wall Art Style
class SmartFocusBanner extends ConsumerStatefulWidget {
  const SmartFocusBanner({super.key});

  @override
  ConsumerState<SmartFocusBanner> createState() => _SmartFocusBannerState();
}

class _SmartFocusBannerState extends ConsumerState<SmartFocusBanner> {
  late List<MotivationItem> _quotes;
  int _quoteIndex = 0;

  @override
  void initState() {
    super.initState();
    _quotes = MotivationService.getAllItems();
    if (_quotes.isNotEmpty) {
      _quoteIndex = Random().nextInt(_quotes.length);
    }
  }

  void _cycleQuote() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_quotes.isNotEmpty) {
        _quoteIndex = (_quoteIndex + 1) % _quotes.length;
      }
    });
  }

  List<Widget> _buildQuoteWidgets(String text, Color textColor) {
    final cleanText = text.replaceAll('**', '').trim();
    final commaParts = cleanText.split(',');

    // Farklı canlı neon/metalik vurgu renkleri paleti (her sloganda değişir)
    const List<Color> keywordColors = <Color>[
      Color(0xFF69F0AE), // Neon Emerald
      Color(0xFF00E5FF), // Electric Cyan
      Color(0xFFFFD700), // Metallic Gold
      Color(0xFFFF5252), // Coral Red
      Color(0xFFE040FB), // Magenta Purple
      Color(0xFFFFAB40), // Warm Amber
    ];
    final Color keywordColor = keywordColors[_quoteIndex % keywordColors.length];

    // Her slogan için farklı şık duvar yazısı / tipografi stili
    TextStyle getWallFont({required double fontSize, required FontWeight fontWeight, Color? color}) {
      switch (_quoteIndex % 5) {
        case 0:
          return GoogleFonts.cinzel(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
            letterSpacing: 1.2,
          );
        case 1:
          return GoogleFonts.playfairDisplay(
            fontSize: fontSize,
            fontWeight: fontWeight,
            fontStyle: FontStyle.italic,
            color: color,
            letterSpacing: 0.8,
          );
        case 2:
          return GoogleFonts.syne(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
            letterSpacing: 1.0,
          );
        case 3:
          return GoogleFonts.outfit(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
            letterSpacing: 0.5,
          );
        default:
          return GoogleFonts.jetBrainsMono(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
            letterSpacing: 0.5,
          );
      }
    }

    if (commaParts.length >= 2) {
      final prefix = '${commaParts[0].trim()},';
      final remainder = commaParts.sublist(1).join(',').trim();

      final words = remainder.split(' ');
      String focalWord = words.isNotEmpty ? words[0].toUpperCase() : "";
      if (words.length > 1 && words[0].length < 4) {
        focalWord = "${words[0]} ${words[1]}".toUpperCase();
      }
      final suffix = words.length > 2 ? words.sublist(2).join(' ') : (words.length == 2 ? "" : remainder);

      return <Widget>[
        Text(
          prefix,
          textAlign: TextAlign.center,
          style: getWallFont(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          focalWord,
          textAlign: TextAlign.center,
          style: getWallFont(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: keywordColor,
          ),
        ),
        if (suffix.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            suffix,
            textAlign: TextAlign.center,
            style: getWallFont(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ];
    } else {
      return <Widget>[
        Text(
          cleanText,
          textAlign: TextAlign.center,
          style: getWallFont(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayCycleTheme =
        DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    final Color bodyTextColor = dayCycleTheme.textPrimary;

    String bodyText;
    if (_quotes.isNotEmpty) {
      bodyText = _quotes[_quoteIndex].content.replaceAll('**', '').trim();
    } else {
      bodyText = "Her yeni gün, daha temiz ve güçlü bir akciğer için yeni bir şanstır.";
    }

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: GestureDetector(
          onTap: _cycleQuote,
          onLongPress: () {
            HapticFeedback.mediumImpact();
            Clipboard.setData(ClipboardData(text: bodyText));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Motivasyon sözü panoya kopyalandı!"),
                duration: Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          behavior: HitTestBehavior.opaque,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: _buildQuoteWidgets(bodyText, bodyTextColor),
          ),
        ),
      ),
    );
  }
}
