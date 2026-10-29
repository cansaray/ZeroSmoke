import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/procedural_animations.dart';
import '../providers/stats_provider.dart';

class DreamChestCard extends ConsumerStatefulWidget {
  final double progress;
  final String? goalName;
  final double? goalCost;

  const DreamChestCard({
    super.key,
    required this.progress,
    this.goalName,
    this.goalCost,
  });

  @override
  ConsumerState<DreamChestCard> createState() => _DreamChestCardState();
}

class _DreamChestCardState extends ConsumerState<DreamChestCard> {
  bool _burstTrigger = false;

  @override
  void didUpdateWidget(DreamChestCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress >= 1.0 && oldWidget.progress < 1.0) {
      _triggerBurst();
    }
  }

  void _triggerBurst() {
    setState(() => _burstTrigger = true);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _burstTrigger = false);
    });
    HapticFeedback.heavyImpact();
  }

  void _showEditDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController(text: widget.goalName);
    final TextEditingController costController = TextEditingController(text: widget.goalCost?.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          "AKILLI HEDEF SANDIĞI",
          style: GoogleFonts.jetBrainsMono(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _buildDialogInput(nameController, "Hayalin Nedir?", Icons.auto_awesome),
            const SizedBox(height: 16),
            _buildDialogInput(costController, "Gerekli Tutar (₺)", Icons.payments, isNumber: true),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(DynamicTranslations.get(ref.read(localeProvider).languageCode, 'cancel').toUpperCase(), style: GoogleFonts.jetBrainsMono(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () async {
              final String name = nameController.text;
              final double cost = double.tryParse(costController.text) ?? 0.0;
              if (name.isNotEmpty && cost > 0) {
                final UserStats? stats = await ref.read(userStatsNotifierProvider.future);
                if (stats != null) {
                  final UserStats updatedStats = stats
                    ..dreamChestName = name
                    ..dreamChestCost = cost;
                  await ref.read(userStatsNotifierProvider.notifier).updateStats(updatedStats);
                }
                if (context.mounted) Navigator.pop(context);
                HapticFeedback.mediumImpact();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(DynamicTranslations.get(ref.read(localeProvider).languageCode, 'save').toUpperCase(), style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogInput(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: GoogleFonts.jetBrainsMono(color: Colors.white),
      decoration: InputDecoration(
        labelText: label.toUpperCase(),
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold),
        prefixIcon: Icon(icon, color: Colors.white24, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isCompleted = widget.progress >= 1.0;

    return ParticleBurst(
      trigger: _burstTrigger,
      color: colorScheme.secondary,
      child: GestureDetector(
        onTap: () => _showEditDialog(context),
        child: GlassContainer(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    isCompleted ? Icons.workspace_premium_rounded : Icons.auto_fix_high_rounded,
                    color: isCompleted ? Colors.amber : colorScheme.secondary,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "AKILLI HEDEF SANDIĞI",
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: isCompleted ? Colors.amber : colorScheme.secondary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  if (isCompleted)
                    const SuccessCheckmark(color: Colors.amber, size: 16)
                  else
                    Text(
                      "%${(widget.progress * 100).toInt()}",
                      style: GoogleFonts.jetBrainsMono(
                        color: colorScheme.secondary.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _buildProceduralProgressBar(colorScheme, isCompleted),
              const SizedBox(height: 16),
              Text(
                isCompleted
                    ? "${widget.goalName ?? "Hedefine"} ULAŞTIN! 🎉"
                    : "${widget.goalName ?? "Hedefine"} %${(widget.progress * 100).toStringAsFixed(1)} yaklaştın.",
                style: TextStyle(
                  color: isCompleted ? Colors.amber : colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProceduralProgressBar(ColorScheme colorScheme, bool isCompleted) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double totalWidth = constraints.maxWidth;
        return Stack(
          children: <Widget>[
            Container(
              height: 12,
              width: totalWidth,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              height: 12,
              width: totalWidth * widget.progress.clamp(0.0, 1.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isCompleted
                      ? <Color>[Colors.amber, Colors.orange]
                      : <Color>[colorScheme.secondary, colorScheme.secondary.withValues(alpha: 0.6)],
                ),
                borderRadius: BorderRadius.circular(6),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: (isCompleted ? Colors.amber : colorScheme.secondary).withValues(alpha: 0.4),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: isCompleted
                  ? Center(
                      child: Container(
                        height: 2,
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        );
      },
    );
  }
}
