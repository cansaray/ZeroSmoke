import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/widgets/procedural_animations.dart';
import '../providers/dashboard_provider.dart';
import '../providers/stats_provider.dart';
import '../../domain/models/dream_chest_goal.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class DreamChestScreen extends ConsumerStatefulWidget {
  const DreamChestScreen({super.key});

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
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: "HAYAL SANDIĞI",
        titleStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: <Widget>[
          // Background mesh gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomRight,
                  end: Alignment.topLeft,
                  colors: <Color>[
                    colorScheme.primary.withValues(alpha: 0.03),
                    theme.scaffoldBackgroundColor,
                    colorScheme.secondary.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ),
          
          statsAsync.when(
            data: (QuitStats stats) => Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 20),
                    _buildAnimatedItem(0, _buildSavingsSummary(stats, theme)),
                    const SizedBox(height: 32),
                    _buildAnimatedItem(1, 
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 4,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                "HEDEFLERİN",
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.4),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () => _showAddGoalDialog(context, ref, theme),
                            icon: Icon(Icons.add_circle_outline_rounded, size: 18, color: colorScheme.primary),
                            label: Text(
                              "Yeni Ekle", 
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.primary, 
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: treeState.savingsGoals.isEmpty
                          ? _buildEmptyState(theme)
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 120, top: 16),
                              physics: const BouncingScrollPhysics(),
                              itemCount: treeState.savingsGoals.length,
                              itemBuilder: (BuildContext context, int index) {
                                final DreamChestGoal goal = treeState.savingsGoals[index];
                                return _buildAnimatedItem(index + 2, 
                                  _GoalCard(
                                    goal: goal,
                                    currentSavings: stats.savedMoney,
                                    theme: theme,
                                    onDelete: () => ref.read(dashboardNotifierProvider.notifier).deleteSavingsGoal(goal.id),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            loading: () => Center(child: CircularProgressIndicator(color: colorScheme.primary)),
            error: (Object e, StackTrace s) => Center(child: Text("Hata: $e", style: TextStyle(color: colorScheme.error))),
          ),
        ],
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

  Widget _buildSavingsSummary(QuitStats stats, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: <Widget>[
          Text(
            "TOPLAM BİRİKİM",
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "₺${stats.savedMoney.toStringAsFixed(2)}",
            style: GoogleFonts.jetBrainsMono(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
              letterSpacing: -1.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Sigaraya harcamadığın her kuruş senin özgürlüğün.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.inventory_2_rounded, size: 64, color: theme.colorScheme.onSurface.withValues(alpha: 0.05)),
          const SizedBox(height: 24),
          Text(
            "Henüz bir hayal kurmadın mı?",
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Sigara parasını nereye harcayacağını seç ve motivasyonunu artır!",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, WidgetRef ref, ThemeData theme) {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    final ColorScheme colorScheme = theme.colorScheme;
    
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: colorScheme.onSurface.withValues(alpha: 0.1))),
        title: Text("YENİ HAYAL EKLE", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 1)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: titleController,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: "Hayalin Nedir?",
                labelStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.4)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: "Gerekli Tutar (₺)",
                labelStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.4)),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("İptal", style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.4))),
          ),
          ElevatedButton(
            onPressed: () {
              final double amount = double.tryParse(amountController.text) ?? 0.0;
              if (titleController.text.isNotEmpty && amount > 0) {
                ref.read(dashboardNotifierProvider.notifier).addSavingsGoal(
                  titleController.text,
                  amount,
                  "🎁", // Default icon
                );
                Navigator.pop(context);
                HapticFeedback.heavyImpact();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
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
  final ThemeData theme;
  final VoidCallback onDelete;

  const _GoalCard({
    required this.goal,
    required this.currentSavings,
    required this.theme,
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
    final ThemeData theme = widget.theme;
    final ColorScheme colorScheme = theme.colorScheme;
    final double progress = (widget.currentSavings / widget.goal.targetAmount).clamp(0.0, 1.0);
    final bool isCompleted = progress >= 1.0;

    return GestureDetector(
      onTap: isCompleted ? _triggerBurst : null,
      child: ParticleBurst(
        trigger: _animateBurst,
        color: colorScheme.primary,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isCompleted ? colorScheme.primary.withValues(alpha: 0.4) : colorScheme.onSurface.withValues(alpha: 0.05),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isCompleted ? colorScheme.primary.withValues(alpha: 0.1) : colorScheme.onSurface.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Text(widget.goal.iconPath ?? "🎁", style: const TextStyle(fontSize: 24)),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.goal.title ?? "İsimsiz Hayal",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            "Hedef: ₺${widget.goal.targetAmount.toStringAsFixed(0)}",
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.4),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_sweep_rounded, size: 22, color: colorScheme.error.withValues(alpha: 0.5)),
                    onPressed: widget.onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    "%${(progress * 100).toInt()}",
                    style: GoogleFonts.jetBrainsMono(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: isCompleted ? colorScheme.primary : colorScheme.onSurface,
                    ),
                  ),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SuccessCheckmark(size: 16, color: colorScheme.primary),
                          const SizedBox(width: 6),
                          Text(
                            "BAŞARILDI!",
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w900, 
                              color: colorScheme.primary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Stack(
                children: <Widget>[
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeOutCubic,
                    height: 10,
                    width: MediaQuery.of(context).size.width * 0.7 * progress,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          colorScheme.primary.withValues(alpha: 0.6),
                          colorScheme.primary,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: <BoxShadow>[
                        if (progress > 0)
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
