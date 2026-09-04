import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/theme/debug_time_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_layout_provider.dart';
import '../../domain/models/settings_search_item.dart';
import '../providers/notification_provider.dart';
import '../providers/watermark_settings_provider.dart';
import '../../../../core/providers/wallpaper_blend_provider.dart';
import '../../../../core/widgets/animated_chevron_glow_indicator.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const Map<String, String> languages = <String, String>{
    'en': 'English',
    'tr': 'Türkçe',
    'de': 'Deutsch',
    'es': 'Español',
    'zh': '中文',
    'fr': 'Français',
  };

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final Map<String, GlobalKey> _accordionKeys = <String, GlobalKey>{};
  final Map<String, ExpansionTileController> _accordionControllers = <String, ExpansionTileController>{};

  Timer? _searchDebounce;
  String _searchQuery = '';
  String? _expandedCategoryId;

  @override
  void initState() {
    super.initState();
    // Ephemeral State Reset: Default all accordions to collapsed state upon screen entry
    _expandedCategoryId = null;
    _searchFocusNode.addListener(_onSearchFocusChanged);
  }

  void _onSearchFocusChanged() {
    if (_searchFocusNode.hasFocus && _expandedCategoryId != null) {
      _accordionControllers[_expandedCategoryId]?.collapse();
      setState(() {
        _expandedCategoryId = null;
      });
    }
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onSearchFocusChanged);
    _searchFocusNode.dispose();
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Enforces Exclusive Single-Expansion & Auto-Scroll Focus to Viewport Center
  void _onAccordionExpanded(String categoryId, bool isExpanded) {
    if (isExpanded) {
      if (_expandedCategoryId != null && _expandedCategoryId != categoryId) {
        _accordionControllers[_expandedCategoryId]?.collapse();
      }

      setState(() {
        _expandedCategoryId = categoryId;
      });

      // Accordion Auto-Scroll Focus
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final GlobalKey? key = _accordionKeys[categoryId];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(
            key!.currentContext!,
            alignment: 0.5,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      });
    } else if (_expandedCategoryId == categoryId) {
      setState(() {
        _expandedCategoryId = null;
      });
    }
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() {
          _searchQuery = query.trim().toLowerCase();
        });
      }
    });
  }

  String _getDebugTimeLabel(DebugTimeTheme theme) {
    switch (theme) {
      case DebugTimeTheme.realTime:
        return "Gerçek Zamanlı (Cihaz)";
      case DebugTimeTheme.morning:
        return "Sabah (Light)";
      case DebugTimeTheme.afternoon:
        return "Öğle (Light)";
      case DebugTimeTheme.evening:
        return "Akşam (Dark)";
      case DebugTimeTheme.night:
        return "Gece (Dark)";
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Locale currentLocale = ref.watch(localeProvider);
    final String currentFont = ref.watch(fontProvider);
    final bool isMaster = ref.watch(isMasterThemeEnabledProvider);
    final Color activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);
    final notificationSettings = ref.watch(notificationProvider);
    final watermarkSettings = ref.watch(watermarkSettingsProvider);
    final dashboardLayout = ref.watch(dashboardLayoutProvider);
    final debugTimeTheme = ref.watch(debugTimeProvider);

    final bgScope = DynamicBackgroundScope.of(context);
    final Color bgColor = bgScope?.primaryColor ?? Colors.black;
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final Color glassBorderColor = Colors.white.withValues(alpha: 0.12);

    final double bottomInset = MediaQuery.of(context).padding.bottom;
    final double scrollBottomMargin = bottomInset + 145.0;

    // Structured Settings Categories Data Definition
    final List<SettingsCategoryGroup> categories = <SettingsCategoryGroup>[
      const SettingsCategoryGroup(
        id: 'appearance',
        title: "GÖRÜNÜM & ÖZELLEŞTİRME",
        subtitle: "Dil, font ve bildirim tercihleri",
        icon: Icons.palette_outlined,
        items: <SettingsSearchItem>[
          SettingsSearchItem(
            id: 'language',
            title: "Uygulama Dili",
            subtitle: "Türkçe, English, Deutsch vb.",
            icon: Icons.translate_rounded,
            categoryId: 'appearance',
            keywords: <String>['dil', 'language', 'l10n', 'almanca', 'ingilizce'],
          ),
          SettingsSearchItem(
            id: 'font',
            title: "Yazı Tipi",
            subtitle: "Tipografi ve karakter stili",
            icon: Icons.font_download_outlined,
            categoryId: 'appearance',
            keywords: <String>['font', 'yazı', 'karakter', 'tipografi'],
          ),
          SettingsSearchItem(
            id: 'notifications',
            title: "Başarı Bildirimleri",
            subtitle: "Önemli kilometre taşlarında bildirim al",
            icon: Icons.emoji_events_outlined,
            categoryId: 'appearance',
            keywords: <String>['bildirim', 'notification', 'başarı', 'uyarı'],
          ),
        ],
      ),
      const SettingsCategoryGroup(
        id: 'watermark',
        title: "FİLİGRAN AYARLARI",
        subtitle: "Desen, şeffaflık ve boyut özelleştirmesi",
        icon: Icons.grain_rounded,
        items: <SettingsSearchItem>[
          SettingsSearchItem(
            id: 'watermark_toggle',
            title: "Arka Plan Filigranı",
            subtitle: "Rüzgar ve vizyon sembolü desenleri",
            icon: Icons.grain_rounded,
            categoryId: 'watermark',
            keywords: <String>['filigran', 'watermark', 'desen', 'arka plan', 'şeffaflık'],
          ),
        ],
      ),
      const SettingsCategoryGroup(
        id: 'layout',
        title: "ANA SAYFA DÜZENİ",
        subtitle: "Dashboard kart görünürlük tercihleri",
        icon: Icons.dashboard_customize_outlined,
        items: <SettingsSearchItem>[
          SettingsSearchItem(
            id: 'financial',
            title: "Finansal Tasarruf Kartı",
            subtitle: "Cepte Kalan Para (₺)",
            icon: Icons.account_balance_wallet_rounded,
            categoryId: 'layout',
            keywords: <String>['finans', 'para', 'tasarruf', 'tl', 'bütçe'],
          ),
          SettingsSearchItem(
            id: 'cigarettes',
            title: "İçilmeyen Sigara Kartı",
            subtitle: "İçilmeyen Sigara (Adet)",
            icon: Icons.smoke_free_rounded,
            categoryId: 'layout',
            keywords: <String>['sigara', 'adet', 'sayı', 'duman'],
          ),
          SettingsSearchItem(
            id: 'health',
            title: "Yaklaşan Biyolojik Hedef",
            subtitle: "Sıradaki sağlık iyileşmesi kartı",
            icon: Icons.favorite_rounded,
            categoryId: 'layout',
            keywords: <String>['sağlık', 'biyolojik', 'iyileşme', 'kalp', 'akciğer'],
          ),
        ],
      ),
    ];

    final bool isSearching = _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: l10n.settingsTitle,
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          fontSize: 18,
          letterSpacing: 1.2,
          color: getAdaptiveTextColor(bgColor),
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, scrollBottomMargin),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                // 1. In-Page Dynamic Search Bar
                _buildSearchBar(
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                ),
                const SizedBox(height: 18),

                // Debug Time Controller (Açılır/Kapanır Kart)
                if (!isSearching || 'zaman debug zaman dili'.contains(_searchQuery))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildAccordionCategoryCard(
                      categoryId: 'debug',
                      title: "ZAMAN TEMASI (DEBUG)",
                      subtitle: "Sanal zaman ve aydınlatma modu",
                      icon: Icons.access_time_rounded,
                      activeColor: activeColor,
                      glassFill: glassFill,
                      glassBorderColor: glassBorderColor,
                      isForceExpanded: isSearching,
                      children: <Widget>[
                        _buildGlassExpansionCard(
                          icon: Icons.schedule_rounded,
                          title: "Zaman Modu",
                          value: _getDebugTimeLabel(debugTimeTheme),
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          children: DebugTimeTheme.values
                              .map((DebugTimeTheme t) => _buildSelectionItem(
                                    _getDebugTimeLabel(t),
                                    debugTimeTheme == t,
                                    activeColor,
                                    () => ref.read(debugTimeProvider.notifier).state = t,
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),

                // 2. Özelleştirme Accordion
                if (categories[0].matches(_searchQuery))
                  _buildAccordionCategoryCard(
                    categoryId: 'appearance',
                    title: "GÖRÜNÜM & ÖZELLEŞTİRME",
                    subtitle: "Dil, font ve bildirim tercihleri",
                    icon: Icons.palette_outlined,
                    activeColor: activeColor,
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    isForceExpanded: isSearching,
                    children: <Widget>[
                      _buildGlassExpansionCard(
                        icon: Icons.translate_rounded,
                        title: "Uygulama Dili",
                        value: languages[currentLocale.languageCode] ?? "Türkçe",
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'uygulama dili translate'.contains(_searchQuery),
                        children: languages.entries
                            .map((MapEntry<String, String> e) => _buildSelectionItem(
                                  e.value,
                                  currentLocale.languageCode == e.key,
                                  activeColor,
                                  () => ref.read(localeProvider.notifier).setLocale(Locale(e.key)),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      _buildGlassExpansionCard(
                        icon: Icons.font_download_outlined,
                        title: "Yazı Tipi",
                        value: currentFont,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'yazı tipi font kararakter'.contains(_searchQuery),
                        children: availableFonts
                            .map((String f) => _buildSelectionItem(
                                  f,
                                  currentFont == f,
                                  activeColor,
                                  () => ref.read(fontProvider.notifier).setFont(f),
                                  font: f,
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      _buildGlassSwitchCard(
                        title: "Başarı Bildirimleri",
                        subtitle: "Önemli kilometre taşlarında bildirim al",
                        icon: Icons.emoji_events_outlined,
                        value: notificationSettings.milestonesEnabled,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'başarı bildirimleri uyarı'.contains(_searchQuery),
                        onChanged: (bool value) {
                          ref.read(notificationProvider.notifier).toggleMilestones(value);
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildGlassExpansionCard(
                        icon: Icons.layers_outlined,
                        title: "Arka Plan Karıştırma (Blend)",
                        value: ref.watch(wallpaperBlendModeProvider).label,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'arka plan blend karıştırma soft light overlay'.contains(_searchQuery),
                        children: WallpaperBlendOption.values
                            .map((WallpaperBlendOption option) => _buildSelectionItem(
                                  option.label,
                                  ref.watch(wallpaperBlendModeProvider) == option,
                                  activeColor,
                                  () => ref.read(wallpaperBlendModeProvider.notifier).setBlendOption(option),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                if (categories[0].matches(_searchQuery)) const SizedBox(height: 16),

                // 3. Filigran Ayarları Accordion
                if (categories[1].matches(_searchQuery))
                  _buildAccordionCategoryCard(
                    categoryId: 'watermark',
                    title: "FİLİGRAN AYARLARI",
                    subtitle: "Desen, şeffaflık ve boyut özelleştirmesi",
                    icon: Icons.grain_rounded,
                    activeColor: activeColor,
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    isForceExpanded: isSearching,
                    children: <Widget>[
                      _buildGlassSwitchCard(
                        title: "Arka Plan Filigranı",
                        subtitle: "Rüzgar ve vizyon sembolü desenlerini göster",
                        icon: Icons.grain_rounded,
                        value: watermarkSettings.isWatermarkEnabled,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'filigran desen arka plan'.contains(_searchQuery),
                        onChanged: (bool value) {
                          ref.read(watermarkSettingsProvider.notifier).toggleWatermark(value);
                        },
                      ),
                      if (watermarkSettings.isWatermarkEnabled) ...<Widget>[
                        const SizedBox(height: 10),
                        _buildGlassExpansionCard(
                          icon: Icons.opacity_rounded,
                          title: "Filigran Modu",
                          value: watermarkSettings.intensity == WatermarkIntensity.light
                              ? "Hafif"
                              : watermarkSettings.intensity == WatermarkIntensity.distinct
                                  ? "Belirgin"
                                  : watermarkSettings.intensity == WatermarkIntensity.custom
                                      ? "Özel"
                                      : "Kapalı",
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          children: <Widget>[
                            _buildSelectionItem(
                              "Hafif (%4.5)",
                              watermarkSettings.intensity == WatermarkIntensity.light,
                              activeColor,
                              () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.light),
                            ),
                            _buildSelectionItem(
                              "Belirgin (%9.5)",
                              watermarkSettings.intensity == WatermarkIntensity.distinct,
                              activeColor,
                              () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.distinct),
                            ),
                            _buildSelectionItem(
                              "Özel (Manuel Slider)",
                              watermarkSettings.intensity == WatermarkIntensity.custom,
                              activeColor,
                              () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.custom),
                            ),
                            _buildSelectionItem(
                              "Kapalı",
                              watermarkSettings.intensity == WatermarkIntensity.off,
                              activeColor,
                              () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.off),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildGlassSliderCard(
                          title: "Filigran Boyutu",
                          valueLabel: "${watermarkSettings.size.toInt()} px",
                          icon: Icons.photo_size_select_large_rounded,
                          value: watermarkSettings.size,
                          min: 16.0,
                          max: 40.0,
                          divisions: 24,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          onChanged: (double val) {
                            ref.read(watermarkSettingsProvider.notifier).setSize(val);
                          },
                        ),
                        const SizedBox(height: 10),
                        _buildGlassSliderCard(
                          title: "Filigran Şeffaflığı",
                          valueLabel: "%${(watermarkSettings.opacity * 100).toInt()}",
                          icon: Icons.tune_rounded,
                          value: watermarkSettings.opacity,
                          min: 0.01,
                          max: 0.20,
                          divisions: 19,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          onChanged: (double val) {
                            ref.read(watermarkSettingsProvider.notifier).setCustomOpacity(val);
                          },
                        ),
                      ],
                    ],
                  ),
                if (categories[1].matches(_searchQuery)) const SizedBox(height: 16),

                // 4. Ana Sayfa Düzeni Accordion
                if (categories[2].matches(_searchQuery))
                  _buildAccordionCategoryCard(
                    categoryId: 'layout',
                    title: "ANA SAYFA DÜZENİ",
                    subtitle: "Dashboard kart görünürlük tercihleri",
                    icon: Icons.dashboard_customize_outlined,
                    activeColor: activeColor,
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    isForceExpanded: isSearching,
                    children: <Widget>[
                      _buildGlassSwitchCard(
                        title: "Finansal Tasarruf Kartı",
                        subtitle: "Cepte Kalan Para (₺)",
                        icon: Icons.account_balance_wallet_rounded,
                        value: dashboardLayout.showFinancialSummary,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'finansal para bütçe tasarruf'.contains(_searchQuery),
                        onChanged: (bool val) {
                          ref.read(dashboardLayoutProvider.notifier).toggleFinancial(val);
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildGlassSwitchCard(
                        title: "İçilmeyen Sigara Kartı",
                        subtitle: "İçilmeyen Sigara (Adet)",
                        icon: Icons.smoke_free_rounded,
                        value: dashboardLayout.showCigarettesSummary,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'sigara duman adet'.contains(_searchQuery),
                        onChanged: (bool val) {
                          ref.read(dashboardLayoutProvider.notifier).toggleCigarettes(val);
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildGlassSwitchCard(
                        title: "Yaklaşan Biyolojik Hedef",
                        subtitle: "Sıradaki sağlık iyileşmesi kartı",
                        icon: Icons.favorite_rounded,
                        value: dashboardLayout.showNextMilestone,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        isHighlighted: isSearching && 'biyolojik sağlık hedef'.contains(_searchQuery),
                        onChanged: (bool val) {
                          ref.read(dashboardLayoutProvider.notifier).toggleNextMilestone(val);
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildGlassSwitchCard(
                        title: "Aşırı İstek / Nefes Egzersizi",
                        subtitle: "Kriz anında hızlı rahatlama kısayolu",
                        icon: Icons.air_rounded,
                        value: dashboardLayout.showQuickRelief,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        onChanged: (bool val) {
                          ref.read(dashboardLayoutProvider.notifier).toggleQuickRelief(val);
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildGlassSwitchCard(
                        title: "Hayal Sandığı İlerlemesi",
                        subtitle: "Hedeflenen hayalin tasarruf durumu",
                        icon: Icons.inventory_2_rounded,
                        value: dashboardLayout.showDreamChest,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        onChanged: (bool val) {
                          ref.read(dashboardLayoutProvider.notifier).toggleDreamChest(val);
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildGlassSwitchCard(
                        title: "Günlük İrade ve Mod Takibi",
                        subtitle: "Günün irade seviyesini kaydetme kartı",
                        icon: Icons.psychology_rounded,
                        value: dashboardLayout.showWillpowerTracker,
                        activeColor: activeColor,
                        glassFill: glassFill,
                        glassBorderColor: glassBorderColor,
                        onChanged: (bool val) {
                          ref.read(dashboardLayoutProvider.notifier).toggleWillpowerTracker(val);
                        },
                      ),
                    ],
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  /// Debounced In-Page Search Bar
  Widget _buildSearchBar({
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: _onSearchChanged,
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: "Ayarlarda ara (örn. filigran, dil, bildirim)...",
              hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white38, fontSize: 13),
              prefixIcon: Icon(Icons.search_rounded, color: activeColor, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ),
    );
  }

  /// Customized Material 3 Glassmorphic Accordion Container
  Widget _buildAccordionCategoryCard({
    required String categoryId,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required List<Widget> children,
    bool isForceExpanded = false,
  }) {
    final bool isExpanded = isForceExpanded || (_expandedCategoryId == categoryId);
    final GlobalKey cardKey = _accordionKeys.putIfAbsent(categoryId, () => GlobalKey());
    final ExpansionTileController tileController =
        _accordionControllers.putIfAbsent(categoryId, () => ExpansionTileController());

    return Container(
      key: cardKey,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14.0, sigmaY: 14.0),
          child: Container(
            decoration: BoxDecoration(
              color: glassFill,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isExpanded ? activeColor.withValues(alpha: 0.45) : glassBorderColor,
                width: isExpanded ? 1.2 : 0.8,
              ),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
                splashColor: activeColor.withValues(alpha: 0.1),
              ),
              child: ExpansionTile(
                controller: tileController,
                initiallyExpanded: isExpanded,
                onExpansionChanged: (bool expanded) {
                  HapticFeedback.selectionClick();
                  _onAccordionExpanded(categoryId, expanded);
                },
                trailing: AnimatedChevronGlowIndicator(
                  isExpanded: isExpanded,
                  activeColor: activeColor,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: activeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: activeColor, size: 22),
                ),
                title: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeInOut,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: isExpanded ? FontWeight.w900 : FontWeight.w700,
                    letterSpacing: isExpanded ? 2.0 : 1.2,
                    color: activeColor,
                  ),
                  child: Text(title),
                ),
                subtitle: Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Colors.white60,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassSliderCard({
    required String title,
    required String valueLabel,
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required ValueChanged<double> onChanged,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: activeColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: activeColor.withValues(alpha: 0.3), width: 0.5),
                    ),
                    child: Text(
                      valueLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: activeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: activeColor,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: activeColor,
                  overlayColor: activeColor.withValues(alpha: 0.2),
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassSwitchCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required ValueChanged<bool> onChanged,
    bool isHighlighted = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isHighlighted ? activeColor.withValues(alpha: 0.15) : glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isHighlighted ? activeColor.withValues(alpha: 0.6) : glassBorderColor,
              width: isHighlighted ? 1.2 : 0.8,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: activeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: activeColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeColor: activeColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassExpansionCard({
    required IconData icon,
    required String title,
    required String value,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required List<Widget> children,
    bool isHighlighted = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          decoration: BoxDecoration(
            color: isHighlighted ? activeColor.withValues(alpha: 0.15) : glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isHighlighted ? activeColor.withValues(alpha: 0.6) : glassBorderColor,
              width: isHighlighted ? 1.2 : 0.8,
            ),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: Icon(icon, color: activeColor, size: 22),
              title: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              trailing: Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  color: activeColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionItem(
    String label,
    bool isSelected,
    Color activeColor,
    VoidCallback onTap, {
    String? font,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      title: Text(
        label,
        style: font != null
            ? GoogleFonts.getFont(font, color: isSelected ? activeColor : Colors.white70)
            : GoogleFonts.plusJakartaSans(color: isSelected ? activeColor : Colors.white70),
      ),
      trailing: isSelected ? Icon(Icons.check_circle_rounded, color: activeColor, size: 20) : null,
    );
  }
}
