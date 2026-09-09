import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/widgets/procedural_animations.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/models/dream_chest_goal.dart';
import '../providers/dashboard_provider.dart';
import '../providers/stats_provider.dart';

const List<Shadow> kSubtleTextShadow = <Shadow>[
  Shadow(color: Colors.black38, blurRadius: 3, offset: Offset(0, 1)),
];

class DreamChestScreen extends ConsumerStatefulWidget {
  const DreamChestScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final DashboardState treeState = ref.watch(dashboardNotifierProvider);
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final ThemeData theme = Theme.of(context);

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
          title: "REWARDS & GOALS",
          titleStyle: GoogleFonts.plusJakartaSans(
            color: dayCycleTheme.textPrimary,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            fontSize: 16,
            shadows: kSubtleTextShadow,
          ),
        ),
        extendBodyBehindAppBar: true,
        body: statsAsync.when(
          data: (QuitStats stats) {
            final double dailyCost = (stats.pricePerPack > 0 && stats.cigarettesPerPack > 0)
                ? (stats.cigarettesPerDay / stats.cigarettesPerPack) * stats.pricePerPack
                : 75.0;

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 20),
                    _buildAnimatedItem(0, _buildSavingsSummary(stats, dayCycleTheme, dailyCost)),
                    const SizedBox(height: 32),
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
                              const SizedBox(width: 12),
                              Text(
                                "TARGETS",
                                style: GoogleFonts.plusJakartaSans(
                                  color: dayCycleTheme.textSecondary,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  letterSpacing: 1.5,
                                  shadows: kSubtleTextShadow,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showAddGoalDialog(context, ref, dayCycleTheme),
                            icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                            label: Text(
                              "+ New Target",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: dayCycleTheme.accentColor,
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
                      child: treeState.savingsGoals.isEmpty
                          ? _buildEmptyState(dayCycleTheme, context, ref)
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 120, top: 16),
                              physics: const BouncingScrollPhysics(),
                              itemCount: treeState.savingsGoals.length,
                              itemBuilder: (BuildContext context, int index) {
                                final DreamChestGoal goal = treeState.savingsGoals[index];
                                return _buildAnimatedItem(
                                  index + 2,
                                  _GoalCard(
                                    goal: goal,
                                    currentSavings: stats.savedMoney,
                                    dailyCost: dailyCost,
                                    theme: theme,
                                    dayCycleTheme: dayCycleTheme,
                                    onDelete: () => ref.read(dashboardNotifierProvider.notifier).deleteSavingsGoal(goal.id),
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
          error: (Object e, StackTrace s) => Center(child: Text("Hata: $e", style: TextStyle(color: theme.colorScheme.error))),
        ),
      ),
    );
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final double start = index * 0.1;
        final double end = start + 0.5;
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0), curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - curve.value)),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildSavingsSummary(QuitStats stats, DayCycleTheme dayCycleTheme, double dailyCost) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          child: Column(
            children: <Widget>[
              Text(
                "TOTAL SAVINGS",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 12,
                  color: dayCycleTheme.textSecondary,
                  shadows: kSubtleTextShadow,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "₺${stats.savedMoney.toStringAsFixed(2)}",
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: dayCycleTheme.textPrimary,
                  letterSpacing: -1.5,
                  shadows: kSubtleTextShadow,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                      color: dayCycleTheme.accentColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Adding ~₺${dailyCost.toStringAsFixed(0)} per day",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: dayCycleTheme.accentColor,
                        shadows: kSubtleTextShadow,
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
    final List<Map<String, dynamic>> suggestions = <Map<String, dynamic>>[
      {"title": "Kulaklık", "icon": "🎧", "price": "1500"},
      {"title": "Ayakkabı", "icon": "👟", "price": "2500"},
      {"title": "Akşam Yemeği", "icon": "☕", "price": "500"},
      {"title": "Akıllı Saat", "icon": "⌚", "price": "4000"},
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
                color: dayCycleTheme.accentColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Kendine Bir Ödül Koy",
              style: GoogleFonts.plusJakartaSans(
                color: dayCycleTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                shadows: kSubtleTextShadow,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "Sigaraya vermediğin parayı somut bir kazanca dönüştür, motivasyonunu katla!",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  color: dayCycleTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  shadows: kSubtleTextShadow,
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
                    shadows: kSubtleTextShadow,
                  ),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.12),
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
        backgroundColor: dayCycleTheme.topSkyColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
        ),
        title: Text(
          "YENİ HEDEF EKLE",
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
                labelText: "Hedefin Nedir?",
                labelStyle: TextStyle(color: dayCycleTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(color: dayCycleTheme.textPrimary),
              decoration: InputDecoration(
                labelText: "Gerekli Tutar (₺)",
                labelStyle: TextStyle(color: dayCycleTheme.textSecondary),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("İptal", style: TextStyle(color: dayCycleTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final double amount = double.tryParse(amountController.text) ?? 0.0;
              if (titleController.text.isNotEmpty && amount > 0) {
                ref.read(dashboardNotifierProvider.notifier).addSavingsGoal(
                  titleController.text,
                  amount,
                  selectedIcon,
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
            child: const Text("EKLE", style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatefulWidget {
  final DreamChestGoal goal;
  final double currentSavings;
  final double dailyCost;
  final ThemeData theme;
  final DayCycleTheme dayCycleTheme;
  final VoidCallback onDelete;

  const _GoalCard({
    required this.goal,
    required this.currentSavings,
    required this.dailyCost,
    required this.theme,
    required this.dayCycleTheme,
    required this.onDelete,
  });

  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard> {
  bool _animateBurst = false;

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

  @override
  Widget build(BuildContext context) {
    final DayCycleTheme dayCycleTheme = widget.dayCycleTheme;
    final double progress = (widget.currentSavings / widget.goal.targetAmount).clamp(0.0, 1.0);
    final bool isCompleted = progress >= 1.0;

    final double remainingAmount = (widget.goal.targetAmount - widget.currentSavings).clamp(0.0, double.infinity);
    final int remainingDays = widget.dailyCost > 0 ? (remainingAmount / widget.dailyCost).ceil() : 0;

    return GestureDetector(
      onTap: isCompleted ? _triggerBurst : null,
      child: ParticleBurst(
        trigger: _animateBurst,
        color: dayCycleTheme.accentColor,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: dayCycleTheme.ambientColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isCompleted
                      ? dayCycleTheme.accentColor.withValues(alpha: 0.50)
                      : Colors.white.withValues(alpha: 0.08),
                  width: isCompleted ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? dayCycleTheme.accentColor.withValues(alpha: 0.15)
                                    : Colors.white.withValues(alpha: 0.08),
                                shape: BoxShape.circle,
                              ),
                              child: Text(widget.goal.iconPath ?? "🎁", style: const TextStyle(fontSize: 22)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    widget.goal.title ?? "İsimsiz Hedef",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w900,
                                      color: dayCycleTheme.textPrimary,
                                      fontSize: 15,
                                      shadows: kSubtleTextShadow,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Biriken: ₺${widget.currentSavings.toStringAsFixed(0)} / ₺${widget.goal.targetAmount.toStringAsFixed(0)}",
                                    style: GoogleFonts.plusJakartaSans(
                                      color: dayCycleTheme.textSecondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      shadows: kSubtleTextShadow,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_sweep_rounded, size: 22, color: Colors.redAccent.withValues(alpha: 0.70)),
                        onPressed: widget.onDelete,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Progress Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        "%${(progress * 100).toInt()}",
                        style: GoogleFonts.jetBrainsMono(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: isCompleted ? dayCycleTheme.accentColor : dayCycleTheme.textPrimary,
                          shadows: kSubtleTextShadow,
                        ),
                      ),
                      if (isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: dayCycleTheme.accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SuccessCheckmark(size: 14, color: dayCycleTheme.accentColor),
                              const SizedBox(width: 6),
                              Text(
                                "BAŞARILDI!",
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w900,
                                  color: dayCycleTheme.accentColor,
                                  letterSpacing: 0.5,
                                  fontSize: 11,
                                  shadows: kSubtleTextShadow,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Glowing Linear Progress Bar
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      return Stack(
                        children: <Widget>[
                          Container(
                            height: 10,
                            width: constraints.maxWidth,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.easeOutCubic,
                            height: 10,
                            width: constraints.maxWidth * progress,
                            decoration: BoxDecoration(
                              color: dayCycleTheme.accentColor,
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: dayCycleTheme.accentColor.withValues(alpha: 0.50),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  // Bottom-Right Dynamic Motivational Pace Badge
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: dayCycleTheme.accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: dayCycleTheme.accentColor.withValues(alpha: 0.35),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        isCompleted
                            ? "🎉 Hedefine Ulaştın!"
                            : (remainingDays == 1 ? "Yarın senin!" : "Bu hızla $remainingDays gün içinde senin!"),
                        style: GoogleFonts.plusJakartaSans(
                          color: dayCycleTheme.accentColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          shadows: kSubtleTextShadow,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
