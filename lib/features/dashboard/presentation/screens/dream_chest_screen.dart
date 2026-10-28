import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/widgets/procedural_animations.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../domain/models/dream_chest_goal.dart';
import '../providers/dashboard_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/hero_timer_card.dart';

String formatCurrency(double amount, {String symbol = '₺', int decimals = 2}) {
  return CurrencyFormatter.format(amount, symbol: symbol, decimals: decimals);
}

class DreamChestScreen extends ConsumerStatefulWidget {
  const DreamChestScreen({super.key});

  static String getLocalizedGoalTitle(String originalTitle, String langCode) {
    final Map<String, String> presetKeys = {
      "Kahve & Çikolata": "preset_coffee_dessert",
      "Kitap & Dergi": "preset_daily_pleasure",
      "Sinema Bilet & Mısır": "preset_cinema",
      "Akşam Yemeği": "preset_entertainment",
      "Tiyatro & Konser Bileti": "preset_entertainment",
      "Kablosuz Kulaklık": "preset_headphones",
      "Masaj & Spa Seansı": "preset_health_sports",
      "Spor Ayakkabı": "preset_sneakers",
      "Güneş Gözlüğü": "preset_health_sports",
      "Akıllı Saat / Bileklik": "preset_smartwatch",
      "Şık Mont / Ceket": "preset_lifestyle",
      "Hafta Sonu Doğa Kampı": "preset_getaway",
      "Oyun Konsolu": "preset_entertainment",
      "Yeni Akıllı Telefon": "preset_smartphone",
      "Dizüstü Bilgisayar": "preset_entertainment",
      "Yurt Dışı Tatili": "preset_getaway",
      "Elektrikli Scooter / Motor": "preset_transport",
      "Profesyonel Kamera": "preset_lifestyle",
      "Araç Peşinatı": "preset_car_downpayment",
      "Ev Peşinatı / Yatırım": "preset_big_dream",
    };

    final key = presetKeys[originalTitle];
    if (key != null) {
      return DynamicTranslations.get(langCode, key);
    }
    return originalTitle;
  }

  static final List<DreamChestGoal> defaultGoals = [
    DreamChestGoal(title: "Kahve & Çikolata", targetAmount: 150, iconPath: "☕"),
    DreamChestGoal(title: "Kitap & Dergi", targetAmount: 300, iconPath: "📚"),
    DreamChestGoal(title: "Sinema Bilet & Mısır", targetAmount: 500, iconPath: "🍿"),
    DreamChestGoal(title: "Akşam Yemeği", targetAmount: 850, iconPath: "🍽️"),
    DreamChestGoal(title: "Tiyatro & Konser Bileti", targetAmount: 1200, iconPath: "🎟️"),
    DreamChestGoal(title: "Kablosuz Kulaklık", targetAmount: 1800, iconPath: "🎧"),
    DreamChestGoal(title: "Masaj & Spa Seansı", targetAmount: 2500, iconPath: "💆‍♂️"),
    DreamChestGoal(title: "Spor Ayakkabı", targetAmount: 3800, iconPath: "👟"),
    DreamChestGoal(title: "Güneş Gözlüğü", targetAmount: 5000, iconPath: "🕶️"),
    DreamChestGoal(title: "Akıllı Saat / Bileklik", targetAmount: 7500, iconPath: "⌚"),
    DreamChestGoal(title: "Şık Mont / Ceket", targetAmount: 10000, iconPath: "🧥"),
    DreamChestGoal(title: "Hafta Sonu Doğa Kampı", targetAmount: 15000, iconPath: "🏕️"),
    DreamChestGoal(title: "Oyun Konsolu", targetAmount: 22000, iconPath: "🎮"),
    DreamChestGoal(title: "Yeni Akıllı Telefon", targetAmount: 38000, iconPath: "📱"),
    DreamChestGoal(title: "Dizüstü Bilgisayar", targetAmount: 55000, iconPath: "💻"),
    DreamChestGoal(title: "Yurt Dışı Tatili", targetAmount: 85000, iconPath: "✈️"),
    DreamChestGoal(title: "Elektrikli Scooter / Motor", targetAmount: 120000, iconPath: "🛵"),
    DreamChestGoal(title: "Profesyonel Kamera", targetAmount: 180000, iconPath: "📷"),
    DreamChestGoal(title: "Araç Peşinatı", targetAmount: 300000, iconPath: "🚘"),
    DreamChestGoal(title: "Ev Peşinatı / Yatırım", targetAmount: 500000, iconPath: "🏠"),
  ];

  static Future<void> navigateTo(BuildContext context) {
    HapticFeedback.mediumImpact();
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (BuildContext context) => const DreamChestScreen()),
    );
  }

  @override
  ConsumerState<DreamChestScreen> createState() => _DreamChestScreenState();
}

class _DreamChestScreenState extends ConsumerState<DreamChestScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _appearanceController;

  @override
  void initState() {
    super.initState();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    super.dispose();
  }

  Widget _buildTimelineItem({
    required Widget child,
    required double progress,
    required bool isFirst,
    required bool isLast,
    required DayCycleTheme dayCycleTheme,
    required Color accentColor,
  }) {
    final double clampedProgress = progress.clamp(0.0, 1.0);
    final bool isCompleted = clampedProgress >= 1.0;
    final bool isInProgress = clampedProgress > 0.0 && clampedProgress < 1.0;

    final Color nodeColor = isCompleted
        ? dayCycleTheme.badgeLabelColor
        : (isInProgress ? accentColor : Colors.white24);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Vertical Connected Timeline Bar Column
          SizedBox(
            width: 24,
            child: Column(
              children: [
                // Top connecting line
                Expanded(
                  child: Container(
                    width: 2,
                    color: isFirst
                        ? Colors.transparent
                        : (isCompleted
                            ? dayCycleTheme.badgeLabelColor.withValues(alpha: 0.50)
                            : Colors.white12),
                  ),
                ),
                // Timeline Node Dot
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: nodeColor.withValues(alpha: 0.20),
                    border: Border.all(color: nodeColor, width: 2),
                    boxShadow: (isCompleted || isInProgress)
                        ? [
                            BoxShadow(
                              color: nodeColor.withValues(alpha: 0.40),
                              blurRadius: 8,
                              spreadRadius: 1,
                            )
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: nodeColor,
                      ),
                    ),
                  ),
                ),
                // Bottom connecting line
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast
                        ? Colors.transparent
                        : (isCompleted
                            ? dayCycleTheme.badgeLabelColor.withValues(alpha: 0.50)
                            : Colors.white12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right Content: Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DashboardState dashboardState = ref.watch(dashboardNotifierProvider);
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final ThemeData theme = Theme.of(context);

    // Dinamik sayaç rengi
    final Color dynamicTimerColor = statsAsync.value != null
        ? SmokeFreeColorEngine.getColorForDuration(statsAsync.value!.duration)
        : dayCycleTheme.accentColor;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            dayCycleTheme.topSkyColor,
            dayCycleTheme.horizonColor,
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'dream_chest_title'),
          titleStyle: GoogleFonts.plusJakartaSans(
            color: dayCycleTheme.textPrimary,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            fontSize: 16,
          ),
        ),
        extendBodyBehindAppBar: true,
        body: statsAsync.when(
          data: (QuitStats stats) {
            final double dailyCost = (stats.pricePerPack > 0 && stats.cigarettesPerPack > 0)
                ? (stats.cigarettesPerDay / stats.cigarettesPerPack) * stats.pricePerPack
                : 75.0;

            // Combine and Sort Goals: Smallest targetAmount first
            final List<DreamChestGoal> allGoals = [
              ...dashboardState.savingsGoals,
              ...DreamChestScreen.defaultGoals,
            ];
            allGoals.sort((a, b) => a.targetAmount.compareTo(b.targetAmount));

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 16),
                    _buildAnimatedItem(0, _buildSavingsSummary(stats, dayCycleTheme, dailyCost)),
                    const SizedBox(height: 24),
                    _buildAnimatedItem(
                      1,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 4,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: dayCycleTheme.accentColor,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'my_goals'),
                                style: GoogleFonts.plusJakartaSans(
                                  color: dayCycleTheme.textSecondary,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showAddGoalDialog(context, ref, dayCycleTheme),
                            icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                            label: Text(
                              DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'new_goal'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: dynamicTimerColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: allGoals.isEmpty
                          ? _buildEmptyState(dayCycleTheme, context, ref)
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 120, top: 14),
                              physics: const BouncingScrollPhysics(),
                              itemCount: allGoals.length,
                              itemBuilder: (BuildContext context, int index) {
                                final DreamChestGoal goal = allGoals[index];
                                final bool isDefault = goal.id < 0 || goal.id == -9223372036854775808; // Check if it's default
                                final double progress = (stats.savedMoney / goal.targetAmount).clamp(0.0, 1.0);
                                
                                return _buildAnimatedItem(
                                  index + 2,
                                  _buildTimelineItem(
                                    isFirst: index == 0,
                                    isLast: index == allGoals.length - 1,
                                    progress: progress,
                                    dayCycleTheme: dayCycleTheme,
                                    accentColor: dynamicTimerColor,
                                    child: _GoalCard(
                                      key: ValueKey<int>(goal.id),
                                      goal: goal,
                                      currentSavings: stats.savedMoney,
                                      dailyCost: dailyCost,
                                      theme: theme,
                                      dayCycleTheme: dayCycleTheme,
                                      dynamicTimerColor: dynamicTimerColor,
                                      onDelete: isDefault ? null : () => ref.read(dashboardNotifierProvider.notifier).deleteSavingsGoal(goal.id),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => Center(child: CircularProgressIndicator(color: dayCycleTheme.accentColor)),
          error: (Object e, StackTrace s) => Center(child: Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'error_label')}: $e", style: TextStyle(color: dayCycleTheme.textPrimary))),
        ),
      ),
    );
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final double start = (index * 0.08).clamp(0.0, 0.8);
        final double end = (start + 0.4).clamp(0.0, 1.0);
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start, end, curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 15 * (1 - curve.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildSavingsSummary(QuitStats stats, DayCycleTheme dayCycleTheme, double dailyCost) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: dayCycleTheme.glassCardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: dayCycleTheme.glassBorderColor,
            ),
          ),
          child: Column(
            children: <Widget>[
              Text(
                DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'total_savings_amount'),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  fontSize: 12,
                  color: dayCycleTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatCurrency(stats.savedMoney),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: dayCycleTheme.textPrimary,
                    letterSpacing: -1.0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: dayCycleTheme.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: dayCycleTheme.accentColor.withValues(alpha: 0.30),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                      color: dayCycleTheme.accentText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DynamicTranslations.get(
                        ref.watch(localeProvider).languageCode,
                        'daily_accumulating',
                        params: {'amount': formatCurrency(dailyCost, decimals: 0)},
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: dayCycleTheme.accentText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(DayCycleTheme dayCycleTheme, BuildContext context, WidgetRef ref) {
    final String activeLang = ref.watch(localeProvider).languageCode;
    final List<Map<String, dynamic>> suggestions = <Map<String, dynamic>>[
      {"title": DreamChestScreen.getLocalizedGoalTitle("Kablosuz Kulaklık", activeLang), "icon": "🎧", "price": "1500"},
      {"title": DreamChestScreen.getLocalizedGoalTitle("Spor Ayakkabı", activeLang), "icon": "👟", "price": "2500"},
      {"title": DreamChestScreen.getLocalizedGoalTitle("Akşam Yemeği", activeLang), "icon": "☕", "price": "500"},
      {"title": DreamChestScreen.getLocalizedGoalTitle("Akıllı Saat / Bileklik", activeLang), "icon": "⌚", "price": "4000"},
    ];

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dayCycleTheme.accentColor.withValues(alpha: 0.15),
                border: Border.all(
                  color: dayCycleTheme.accentColor.withValues(alpha: 0.30),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                size: 48,
                color: dayCycleTheme.accentText,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)?.setRewardTitle ?? "Kendine Bir Ödül Koy",
              style: GoogleFonts.plusJakartaSans(
                color: dayCycleTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                AppLocalizations.of(context)?.setRewardDesc ?? "Sigaraya vermediğin parayı somut bir kazanca dönüştür, motivasyonunu katla!",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  color: dayCycleTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: suggestions.map((Map<String, dynamic> item) {
                final String label = "${item['icon']} ${item['title']}";
                return ActionChip(
                  label: Text(label),
                  labelStyle: GoogleFonts.plusJakartaSans(
                    color: dayCycleTheme.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: dayCycleTheme.glassCardColor,
                  side: BorderSide(
                    color: dayCycleTheme.glassBorderColor,
                    width: 0.8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showAddGoalDialog(
                      context,
                      ref,
                      dayCycleTheme,
                      initialTitle: item['title'] as String,
                      initialPrice: item['price'] as String,
                      initialIcon: item['icon'] as String,
                    );
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddGoalDialog(
    BuildContext context,
    WidgetRef ref,
    DayCycleTheme dayCycleTheme, {
    String? initialTitle,
    String? initialPrice,
    String? initialIcon,
  }) {
    final TextEditingController titleController = TextEditingController(text: initialTitle ?? "");
    final TextEditingController amountController = TextEditingController(text: initialPrice ?? "");
    final String selectedIcon = initialIcon ?? "🎁";

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: dayCycleTheme.isLightPhase ? Colors.white : dayCycleTheme.topSkyColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: dayCycleTheme.glassBorderColor),
        ),
        title: Text(
          DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'add_new_goal'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            color: dayCycleTheme.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: titleController,
              style: GoogleFonts.plusJakartaSans(color: dayCycleTheme.textPrimary),
              decoration: InputDecoration(
                labelText: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'goal_name_hint'),
                labelStyle: TextStyle(color: dayCycleTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(color: dayCycleTheme.textPrimary),
              decoration: InputDecoration(
                labelText: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'goal_amount_hint'),
                labelStyle: TextStyle(color: dayCycleTheme.textSecondary),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'cancel'), style: TextStyle(color: dayCycleTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final double amount = double.tryParse(amountController.text) ?? 0.0;
              if (titleController.text.isNotEmpty && amount > 0) {
                final String title = titleController.text;
                ref.read(dashboardNotifierProvider.notifier).addSavingsGoal(
                  title,
                  amount,
                  selectedIcon,
                );
                ref.read(userStatsNotifierProvider.notifier).setActiveDreamChestGoal(
                  title,
                  amount,
                );
                Navigator.pop(context);
                HapticFeedback.heavyImpact();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: dayCycleTheme.accentColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'save'), style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends ConsumerStatefulWidget {
  final DreamChestGoal goal;
  final double currentSavings;
  final double dailyCost;
  final ThemeData theme;
  final DayCycleTheme dayCycleTheme;
  final Color dynamicTimerColor;
  final VoidCallback? onDelete; // Nullable for default goals

  const _GoalCard({
    super.key,
    required this.goal,
    required this.currentSavings,
    required this.dailyCost,
    required this.theme,
    required this.dayCycleTheme,
    required this.dynamicTimerColor,
    this.onDelete,
  });

  @override
  ConsumerState<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends ConsumerState<_GoalCard> with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  bool _showFront = true;
  bool _animateBurst = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    HapticFeedback.mediumImpact();
    if (_showFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _showFront = !_showFront;
    });
  }

  void _triggerBurst() {
    setState(() {
      _animateBurst = true;
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          _animateBurst = false;
        });
      }
    });
    HapticFeedback.mediumImpact();
  }

  void _showEditPriceDialog(BuildContext context) {
    HapticFeedback.mediumImpact();
    final TextEditingController amountController = TextEditingController(
      text: widget.goal.targetAmount.toInt().toString(),
    );
    final DayCycleTheme dayCycleTheme = widget.dayCycleTheme;

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0F141C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: dayCycleTheme.accentColor.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          title: Text(
            DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'edit_goal_price'),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'edit_goal_desc', params: {'title': widget.goal.title ?? 'Hedef'}),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                autofocus: true,
                style: GoogleFonts.plusJakartaSans(color: Colors.white),
                decoration: InputDecoration(
                  labelText: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'new_amount_hint'),
                  labelStyle: GoogleFonts.plusJakartaSans(color: Colors.white60),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'cancel'), style: const TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () {
                final double? newAmount = double.tryParse(amountController.text.trim());
                if (newAmount != null && newAmount > 0) {
                  final String title = widget.goal.title ?? "İsimsiz Hedef";
                  ref.read(dashboardNotifierProvider.notifier).updateSavingsGoalPrice(
                    title,
                    newAmount,
                    iconPath: widget.goal.iconPath,
                    id: widget.goal.id,
                  );

                  final QuitStats? stats = ref.read(quitStatsProvider).value;
                  if (stats?.dreamChestName == title) {
                    ref.read(userStatsNotifierProvider.notifier).setActiveDreamChestGoal(
                      title,
                      newAmount,
                    );
                  }

                  Navigator.pop(dialogContext);
                  HapticFeedback.heavyImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "\"$title\" hedef fiyatı ${formatCurrency(newAmount)} olarak güncellendi! ✨",
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: dayCycleTheme.accentColor,
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: dayCycleTheme.accentColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'save'), style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final DayCycleTheme dayCycleTheme = widget.dayCycleTheme;
    final double progress = (widget.currentSavings / widget.goal.targetAmount).clamp(0.0, 1.0);
    final bool isCompleted = progress >= 1.0;

    final double remainingAmount = (widget.goal.targetAmount - widget.currentSavings).clamp(0.0, double.infinity);

    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final bool isMainGoal = stats?.dreamChestName == widget.goal.title &&
        (stats?.dreamChestCost != null && (stats!.dreamChestCost! - widget.goal.targetAmount).abs() < 0.5);

    final Color percentColor = isCompleted
        ? dayCycleTheme.badgeLabelColor
        : (dayCycleTheme.isLightPhase ? const Color(0xFF0369A1) : dayCycleTheme.accentColor);

    return ParticleBurst(
      trigger: _animateBurst,
      color: dayCycleTheme.accentColor,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: () {
            if (isCompleted) {
              _triggerBurst();
            }
            _toggleFlip();
          },
          child: AnimatedBuilder(
            animation: _flipController,
            builder: (BuildContext context, Widget? child) {
              final double angle = _flipController.value * math.pi;
              final bool isBack = _flipController.value >= 0.5;

              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // perspective
                  ..rotateY(angle),
                alignment: Alignment.center,
                child: isBack
                    ? Transform(
                        transform: Matrix4.identity()..rotateY(math.pi),
                        alignment: Alignment.center,
                        child: _buildGlassCardContainer(
                          dayCycleTheme: dayCycleTheme,
                          isCompleted: isCompleted,
                          child: _buildBackSide(
                            dayCycleTheme: dayCycleTheme,
                            progress: progress,
                            isCompleted: isCompleted,
                            remainingAmount: remainingAmount,
                            isMainGoal: isMainGoal,
                          ),
                        ),
                      )
                    : _buildGlassCardContainer(
                        dayCycleTheme: dayCycleTheme,
                        isCompleted: isCompleted,
                        child: _buildFrontSide(
                          dayCycleTheme: dayCycleTheme,
                          progress: progress,
                          isCompleted: isCompleted,
                          percentColor: percentColor,
                          isMainGoal: isMainGoal,
                        ),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCardContainer({
    required DayCycleTheme dayCycleTheme,
    required bool isCompleted,
    required Widget child,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: dayCycleTheme.glassCardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isCompleted
                  ? dayCycleTheme.accentText.withValues(alpha: 0.60)
                  : dayCycleTheme.glassBorderColor,
              width: isCompleted ? 1.5 : 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildFrontSide({
    required DayCycleTheme dayCycleTheme,
    required double progress,
    required bool isCompleted,
    required Color percentColor,
    required bool isMainGoal,
  }) {
    return Row(
      children: <Widget>[
        // Icon with orbiting segmented HUD progress ring
        CustomPaint(
          size: const Size(48, 48),
          painter: OrbitGaugePainter(
            progress: progress,
            accentColor: percentColor,
            trackColor: dayCycleTheme.isLightPhase
                ? Colors.black.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.12),
          ),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Text(
                widget.goal.iconPath ?? "🎁",
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // Goal Title & Percentage Badge + Main Goal Badge
        Expanded(
          child: Builder(
            builder: (context) {
              final String langCode = ref.watch(localeProvider).languageCode;
              final int pctInt = (progress * 100).toInt();
              final String formattedPct = langCode == 'tr' ? "%$pctInt" : "$pctInt%";
              final String localizedTitle = DreamChestScreen.getLocalizedGoalTitle(widget.goal.title ?? "", langCode);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    localizedTitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: dayCycleTheme.textPrimary,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: percentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          formattedPct,
                          style: GoogleFonts.jetBrainsMono(
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            color: percentColor,
                          ),
                        ),
                      ),
                      if (isMainGoal) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: 0.40),
                              width: 0.6,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 10, color: Color(0xFF10B981)),
                              const SizedBox(width: 2),
                              Text(
                                DynamicTranslations.get(langCode, 'main_goal_badge'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF10B981),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(width: 8),

        // If completed: ONLY a checkmark icon ("ok işareti sadece")
        if (isCompleted)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: dayCycleTheme.badgeLabelColor.withValues(alpha: 0.20),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              color: dayCycleTheme.badgeLabelColor,
              size: 20,
            ),
          )
        else
          Icon(
            Icons.flip_rounded,
            color: dayCycleTheme.textSecondary.withValues(alpha: 0.35),
            size: 18,
          ),
      ],
    );
  }

  Widget _buildBackSide({
    required DayCycleTheme dayCycleTheme,
    required double progress,
    required bool isCompleted,
    required double remainingAmount,
    required bool isMainGoal,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Target Price & Remaining Amount
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'target_price'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: dayCycleTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatCurrency(widget.goal.targetAmount),
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: dayCycleTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => _showEditPriceDialog(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: dayCycleTheme.accentText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      isCompleted ? DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'status') : DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'remaining_amount'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: dayCycleTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      isCompleted
                          ? DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'completed_cheer')
                          : formatCurrency(remainingAmount),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isCompleted
                            ? dayCycleTheme.badgeLabelColor
                            : dayCycleTheme.accentText,
                      ),
                    ),
                  ],
                ),
                if (widget.onDelete != null) ...<Widget>[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: widget.onDelete,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: Colors.redAccent.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Linear Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: dayCycleTheme.accentText.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(
              isCompleted ? dayCycleTheme.badgeLabelColor : dayCycleTheme.accentText,
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Set as Main Goal Action Button / Active Status Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            if (isMainGoal)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.50),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, size: 13, color: Color(0xFF10B981)),
                    const SizedBox(width: 4),
                    Text(
                      DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'main_goal_badge'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              )
            else
              InkWell(
                onTap: () {
                  HapticFeedback.heavyImpact();
                  final String goalTitle = widget.goal.title ?? "İsimsiz Hedef";
                  ref.read(userStatsNotifierProvider.notifier).setActiveDreamChestGoal(
                    goalTitle,
                    widget.goal.targetAmount,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "\"$goalTitle\" ana ekrandaki Hayal Hedefi olarak seçildi! ⭐",
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: dayCycleTheme.accentColor,
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: dayCycleTheme.accentColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: dayCycleTheme.accentColor.withValues(alpha: 0.45),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.push_pin_rounded, size: 11, color: dayCycleTheme.accentText),
                      const SizedBox(width: 4),
                      Text(
                        DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'set_main_goal'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: dayCycleTheme.accentText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _GoalIconProgressRingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _GoalIconProgressRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width / 2) + 3;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final Paint progressPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GoalIconProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
