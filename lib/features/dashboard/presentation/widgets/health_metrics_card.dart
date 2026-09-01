import 'package:flutter/material.dart';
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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label.toUpperCase(), 
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                "${(progress * 100).toInt()}%", 
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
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
                  color: colorScheme.onSurface.withValues(alpha: 0.05),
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
                        color: colorScheme.primary.withValues(alpha: 0.2),
                        blurRadius: 4,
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
