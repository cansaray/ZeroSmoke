import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../domain/models/achievement_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/particle_painter.dart';

class AchievementCard extends StatefulWidget {
  final Achievement achievement;
  final bool isUnlocked;
  final double progress;
  final double scrollOffset;
  final AppLocalizations l10n;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.isUnlocked,
    required this.progress,
    required this.scrollOffset,
    required this.l10n,
  });

  @override
  State<AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<AchievementCard> with TickerProviderStateMixin {
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  Color _getTierColor(AchievementTier tier) {
    switch (tier) {
      case AchievementTier.bronze: return const Color(0xFFCD7F32);
      case AchievementTier.silver: return const Color(0xFFC0C0C0);
      case AchievementTier.gold: return const Color(0xFFFFD700);
    }
  }

  String _getLocalizedTitle() {
    final l = widget.l10n;
    switch (widget.achievement.id) {
      case 'first_day': return l.achievement_title_first_day;
      case 'three_days': return l.achievement_title_three_days;
      case 'one_week': return l.achievement_title_one_week;
      case 'one_month': return l.achievement_title_one_month;
      case 'two_months': return l.achievement_title_two_months;
      case 'three_months': return l.achievement_title_three_months;
      case 'six_months': return l.achievement_title_six_months;
      case 'nine_months': return l.achievement_title_nine_months;
      case 'one_year': return l.achievement_title_one_year;
      case 'two_years': return l.achievement_title_two_years;
      case 'three_years': return l.achievement_title_three_years;
      case 'five_years': return l.achievement_title_five_years;
      case 'ten_years': return l.achievement_title_ten_years;
      case 'fifteen_years': return l.achievement_title_fifteen_years;
      default: return widget.achievement.title;
    }
  }

  String _getLocalizedDesc() {
    final l = widget.l10n;
    switch (widget.achievement.id) {
      case 'first_day': return l.achievement_desc_first_day;
      case 'three_days': return l.achievement_desc_three_days;
      case 'one_week': return l.achievement_desc_one_week;
      case 'one_month': return l.achievement_desc_one_month;
      case 'two_months': return l.achievement_desc_two_months;
      case 'three_months': return l.achievement_desc_three_months;
      case 'six_months': return l.achievement_desc_six_months;
      case 'nine_months': return l.achievement_desc_nine_months;
      case 'one_year': return l.achievement_desc_one_year;
      case 'two_years': return l.achievement_desc_two_years;
      case 'three_years': return l.achievement_desc_three_years;
      case 'five_years': return l.achievement_desc_five_years;
      case 'ten_years': return l.achievement_desc_ten_years;
      case 'fifteen_years': return l.achievement_desc_fifteen_years;
      default: return widget.achievement.description;
    }
  }

  void _showMysteryModal() {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: _getTierColor(widget.achievement.tier).withValues(alpha: 0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_clock_rounded, size: 64, color: _getTierColor(widget.achievement.tier)),
                const SizedBox(height: 24),
                Text(
                  "GİZEMLİ ÖDÜL",
                  style: TextStyle(
                    color: _getTierColor(widget.achievement.tier),
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Bu başarıyı açtığında sana özel bir motivasyon kartı ve yeni bir uygulama teması hediye edilecek!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.5),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getTierColor(widget.achievement.tier),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(
                    DynamicTranslations.get(Localizations.localeOf(context).languageCode, 'btn_continue').toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tierColor = _getTierColor(widget.achievement.tier);
    final double tilt = (widget.scrollOffset * 0.0001).clamp(-0.02, 0.02);

    return InkWell(
      onTap: widget.isUnlocked ? null : _showMysteryModal,
      borderRadius: BorderRadius.circular(28),
      child: Semantics(
        label: "${_getLocalizedTitle()} başarımı, durum: ${widget.isUnlocked ? 'Açık' : 'Kilitli'}",
        child: RepaintBoundary(
          child: Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(tilt),
            alignment: Alignment.center,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: widget.isUnlocked 
                        ? tierColor.withValues(alpha: 0.15) 
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: widget.isUnlocked 
                          ? tierColor.withValues(alpha: 0.35) 
                          : Colors.white.withValues(alpha: 0.20),
                      width: 0.5,
                    ),
                  ),
                  child: Opacity(
                    opacity: widget.isUnlocked ? 1.0 : 0.4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _buildIconSection(tierColor),
                        const SizedBox(height: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _getLocalizedTitle().toUpperCase(),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 11,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getLocalizedDesc(),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 9.5,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildStatusIndicator(theme, tierColor),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconSection(Color tierColor) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (widget.isUnlocked)
          RepaintBoundary(
            child: CustomPaint(
              painter: RadialParticlePainter(
                animation: _particleController,
                color: tierColor,
              ),
              child: const SizedBox(width: 50, height: 50),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: widget.isUnlocked 
                ? tierColor.withValues(alpha: 0.2) 
                : Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.achievement.icon,
            size: 24,
            color: widget.isUnlocked ? tierColor : Colors.white.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(ThemeData theme, Color tierColor) {
    if (!widget.isUnlocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.3), width: 0.5),
        ),
        child: Text(
          widget.l10n.daysCount(widget.achievement.requiredDays.toString()),
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 9, 
            fontWeight: FontWeight.w900, 
            color: Colors.orangeAccent,
          ),
        ),
      );
    }
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: [tierColor, Colors.white],
      ).createShader(bounds),
      child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
    );
  }
}
