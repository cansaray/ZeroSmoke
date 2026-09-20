import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/localization/locale_provider.dart';
import '../../../../../core/models/quote.dart';
import '../../../../../core/services/quote_service.dart';
import '../../../../../core/services/zen_slogan_service.dart';
import '../../../domain/models/zen_slogan.dart';
import 'breathing_text_widget.dart';

/// Trigger provider to allow manual refresh of Zen content (quotes & slogans)
final AutoDisposeStateProvider<int> zenRefreshTriggerProvider =
    StateProvider.autoDispose<int>((_) => 0);

/// Synchronized FutureProvider fetching localized quote and slogan strictly based on active locale.
final AutoDisposeFutureProvider<ZenContent> zenContentProvider =
    FutureProvider.autoDispose<ZenContent>((FutureProviderRef<ZenContent> ref) async {
  // Watch refresh trigger so manual refresh re-runs the future
  ref.watch(zenRefreshTriggerProvider);

  // Strictly watch active locale for automatic reactive language switching
  final Locale locale = ref.watch(localeProvider);
  final String langCode = locale.languageCode.toLowerCase();

  final QuoteService quoteService = ref.read(quoteServiceProvider);
  final ZenSloganService sloganService = ref.read(zenSloganServiceProvider);

  // Fetch localized quote and slogan strictly synchronized with active locale
  final Quote? quote = await quoteService.getRandomQuote(langCode: langCode);
  final ZenSlogan? slogan = await sloganService.getRandomSlogan(langCode: langCode);

  return ZenContent(
    quote: quote ??
        Quote(
          id: 0,
          text: "Discipline is the bridge between goals and accomplishment.",
          author: "Jim Rohn",
          category: "motivation",
        ),
    slogan: slogan ??
        const ZenSlogan(
          id: 1,
          prefix: "CLEAR YOUR MIND,",
          highlight: "TAKE CONTROL.",
        ),
  );
});

/// Clean Zen Recovery Mode View widget.
///
/// Refined, frameless, clutter-free Zen interface featuring:
/// - Human-rhythm organic breathing App Logo (4-second pulse loop)
/// - Strict FutureBuilder / AsyncValue loading state preventing language flash
/// - Dynamic JSON-based slogan & quote with reactive locale synchronization
/// - 0.5px Gradient Divider fading out at edges
/// - Minimalist Dashboard Return Orb Button
class ZenViewWidget extends ConsumerStatefulWidget {
  final Color accentColor;
  final VoidCallback? onReturnToDashboard;

  const ZenViewWidget({
    super.key,
    this.accentColor = const Color(0xFF00E5FF),
    this.onReturnToDashboard,
  });

  @override
  ConsumerState<ZenViewWidget> createState() => _ZenViewWidgetState();
}

class _ZenViewWidgetState extends ConsumerState<ZenViewWidget>
    with TickerProviderStateMixin {
  late final AnimationController _breathingIconController;
  late final Animation<double> _iconScaleAnimation;
  late final Animation<double> _iconGlowAnimation;

  @override
  void initState() {
    super.initState();

    // Organik İkonografi: 4 saniyelik insan nefes ritmi (2s genleşme + 2s daralma)
    _breathingIconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _iconScaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _breathingIconController,
        curve: Curves.easeInOut,
      ),
    );

    _iconGlowAnimation = Tween<double>(begin: 8.0, end: 24.0).animate(
      CurvedAnimation(
        parent: _breathingIconController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _breathingIconController.dispose();
    super.dispose();
  }

  void _handleRefreshContent() {
    HapticFeedback.mediumImpact();
    ref.read(zenRefreshTriggerProvider.notifier).state++;
  }

  String _formatSentenceCase(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed == trimmed.toUpperCase()) {
      final String lower = trimmed.toLowerCase();
      return lower[0].toUpperCase() + lower.substring(1);
    }
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    // Watch provider which strictly synchronizes with locale and handles loading state
    final AsyncValue<ZenContent> zenContentAsync = ref.watch(zenContentProvider);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // 1. Organik İkonografi: Dairesel çerçevesiz, 4 saniyelik nefes alan logo
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _breathingIconController,
                builder: (BuildContext context, Widget? child) {
                  final double scale = _iconScaleAnimation.value;
                  final double glowRadius = _iconGlowAnimation.value;

                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: widget.accentColor.withOpacity(0.35),
                            blurRadius: glowRadius,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/app_icon.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(
                            'assets/icon.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.spa_rounded,
                              color: widget.accentColor,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // 2. Prevent UI Flicker: AsyncValue.when showing loading indicator while loading asset json
            zenContentAsync.when(
              loading: () => SizedBox(
                height: 180,
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(widget.accentColor),
                    strokeWidth: 2.5,
                  ),
                ),
              ),
              error: (Object err, StackTrace stack) => SizedBox(
                height: 180,
                child: Center(
                  child: Text(
                    "Zen içerik yüklenirken hata oluştu.",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              data: (ZenContent content) {
                final String formattedQuoteText =
                    _formatSentenceCase(content.quote.text);
                final String? quoteAuthor =
                    content.quote.author.isNotEmpty ? content.quote.author : null;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Slogan Widget with AnimatedSwitcher
                    GestureDetector(
                      onTap: _handleRefreshContent,
                      behavior: HitTestBehavior.opaque,
                      child: BreathingTextWidget(
                        slogan: content.slogan,
                        accentColor: widget.accentColor,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // İnce Ayırıcı: 0.5px genişliğinde, merkezden uçlara şeffaflaşan çizgi
                    Container(
                      width: 140,
                      height: 0.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.transparent,
                            Colors.white.withOpacity(0.35),
                            Colors.transparent,
                          ],
                          stops: const <double>[0.0, 0.5, 1.0],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Temiz, Renk Disiplinli ve Nefes Alan Tipografi
                    GestureDetector(
                      onTap: _handleRefreshContent,
                      behavior: HitTestBehavior.opaque,
                      child: RepaintBoundary(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 500),
                              child: Text(
                                formattedQuoteText,
                                key: ValueKey<int>(content.quote.id),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            if (quoteAuthor != null) ...<Widget>[
                              const SizedBox(height: 10),
                              Text(
                                "— $quoteAuthor",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white54,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 28),

            // 3. Alt Aksiyonlar (Yenileme & Ana Sayfaya Dönüş Butonları)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _handleRefreshContent,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 20,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),

                if (widget.onReturnToDashboard != null) ...<Widget>[
                  const SizedBox(width: 16),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        widget.onReturnToDashboard!();
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.08),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.18),
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.dashboard_rounded,
                            size: 20,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
