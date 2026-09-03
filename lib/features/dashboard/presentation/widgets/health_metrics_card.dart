import 'package:flutter/material.dart';
import 'package:zero_smoke/core/widgets/dynamic_background_wrapper.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

class HealthMetricsCard extends StatelessWidget {
  final Duration duration;

  const HealthMetricsCard({super.key, required this.duration});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        _buildMetric(context, l10n.healthBloodPressure, _calculateProgress(duration, const Duration(minutes: 20))),
        const SizedBox(height: 12),
        _buildMetric(context, l10n.healthOxygenLevel, _calculateProgress(duration, const Duration(hours: 8))),
        const SizedBox(height: 12),
        _buildMetric(context, l10n.healthTasteSmell, _calculateProgress(duration, const Duration(days: 2))),
        const SizedBox(height: 12),
        _buildMetric(context, l10n.healthLungCapacity, _calculateProgress(duration, const Duration(days: 90))),
      ],
    );
  }

  double _calculateProgress(Duration current, Duration target) {
    return (current.inSeconds / target.inSeconds).clamp(0.0, 1.0);
  }

  Widget _buildMetric(BuildContext context, String label, double progress) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final backgroundScope = DynamicBackgroundScope.of(context);
    final bool isLight = backgroundScope?.isLight ?? (DateTime.now().hour >= 6 && DateTime.now().hour < 18);
    final Color textColor = isLight ? const Color(0xFF1A1A1A) : Colors.white;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isLight ? Colors.black.withOpacity(0.20) : Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isLight ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isLight ? 0.18 : 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label.toUpperCase(), 
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      shadows: [const Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 1))],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "${(progress * 100).toInt()}%", 
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                  shadows: [const Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 1))],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Stack(
            children: <Widget>[
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(seconds: 1),
                curve: Curves.easeOutCubic,
                height: 8,
                width: MediaQuery.of(context).size.width * 0.7 * progress,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      colorScheme.primary.withValues(alpha: 0.6),
                      colorScheme.primary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: <BoxShadow>[
                    if (progress > 0)
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
