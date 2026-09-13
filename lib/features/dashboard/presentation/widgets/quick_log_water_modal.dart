import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../providers/water_intake_provider.dart';

/// Glassmorphic Quick Water Entry Modal with Dual Add/Subtract Actions
class QuickLogWaterModal extends ConsumerStatefulWidget {
  const QuickLogWaterModal({super.key});

  static Future<void> show(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const QuickLogWaterModal(),
      ),
    );
  }

  @override
  ConsumerState<QuickLogWaterModal> createState() => _QuickLogWaterModalState();
}

class _QuickLogWaterModalState extends ConsumerState<QuickLogWaterModal> {
  bool _isManualEntryMode = false;
  final TextEditingController _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _logWaterAmount(int mlAmount) {
    HapticFeedback.lightImpact();
    ref.read(waterIntakeProvider.notifier).addWaterMl(mlAmount);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.water_drop_rounded, color: Colors.cyanAccent, size: 20),
            const SizedBox(width: 8),
            Text(
              "+$mlAmount ml su eklendi! 💧",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _subtractWaterAmount(int mlAmount) {
    HapticFeedback.mediumImpact();
    ref.read(waterIntakeProvider.notifier).subtractWater(mlAmount);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.remove_circle_outline_rounded, color: Colors.amberAccent, size: 20),
            const SizedBox(width: 8),
            Text(
              "-$mlAmount ml su silindi! 💧",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _submitManualEntry() {
    final text = _customController.text.trim();
    final parsed = int.tryParse(text);
    if (parsed != null && parsed > 0) {
      _logWaterAmount(parsed);
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayCycleTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final Color cardBg = dayCycleTheme.glassCardColor;
    final Color borderColor = dayCycleTheme.glassBorderColor;
    final Color accentBlue = dayCycleTheme.accentText;
    final Color textColor = dayCycleTheme.textPrimary;
    final Color subtextColor = dayCycleTheme.textSecondary;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Top drag indicator
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: subtextColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // Title Header
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.water_drop_rounded, color: accentBlue, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    "HIZLI SU KAYDI",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "İçtiğiniz suyu ekleyin veya soldaki eksi butonuyla çıkarın",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: subtextColor,
                ),
              ),
              const SizedBox(height: 20),

              if (!_isManualEntryMode) ...[
                // Dual Action Quick Add Rows
                Row(
                  children: [
                    Expanded(
                      child: _buildDualActionWaterTile(
                        icon: Icons.local_drink_rounded,
                        label: "200 ml",
                        subtitle: "Bardak",
                        amountMl: 200,
                        accentColor: accentBlue,
                        bgCard: cardBg,
                        borderColor: borderColor,
                        textColor: textColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildDualActionWaterTile(
                        icon: Icons.water_drop_rounded,
                        label: "330 ml",
                        subtitle: "Küçük Şişe",
                        amountMl: 330,
                        accentColor: accentBlue,
                        bgCard: cardBg,
                        borderColor: borderColor,
                        textColor: textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildDualActionWaterTile(
                        icon: Icons.sports_bar_rounded,
                        label: "500 ml",
                        subtitle: "Büyük Şişe",
                        amountMl: 500,
                        accentColor: accentBlue,
                        bgCard: cardBg,
                        borderColor: borderColor,
                        textColor: textColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildWaterTile(
                        icon: Icons.keyboard_rounded,
                        label: "Manuel",
                        subtitle: "Özel Miktar",
                        accentColor: accentBlue,
                        bgCard: cardBg,
                        borderColor: borderColor,
                        textColor: textColor,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _isManualEntryMode = true;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    "💡 Her butonun solundaki (-) simgesiyle suyu azaltabilirsiniz.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.amberAccent.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ] else ...[
                // Manual Entry TextField Mode
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: accentBlue.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _customController,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                        decoration: InputDecoration(
                          hintText: "Örn: 750",
                          hintStyle: GoogleFonts.plusJakartaSans(
                            color: subtextColor.withValues(alpha: 0.6),
                          ),
                          suffixText: "ml",
                          suffixStyle: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: accentBlue,
                          ),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _submitManualEntry(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _isManualEntryMode = false;
                                });
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                "İptal",
                                style: GoogleFonts.plusJakartaSans(
                                  color: subtextColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submitManualEntry,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                "Ekle",
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDualActionWaterTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required int amountMl,
    required Color accentColor,
    required Color bgCard,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Row(
        children: [
          // a) Small subtle red/amber minus button on the left
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _subtractWaterAmount(amountMl),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amberAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.4)),
                ),
                child: const Icon(
                  Icons.remove_circle_outline_rounded,
                  color: Colors.amberAccent,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // b) Main Add button next to it
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _logWaterAmount(amountMl),
                onLongPress: () => _subtractWaterAmount(amountMl),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: accentColor, size: 24),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: textColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color accentColor,
    required Color bgCard,
    required Color borderColor,
    required Color textColor,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        splashColor: accentColor.withValues(alpha: 0.3),
        highlightColor: accentColor.withValues(alpha: 0.1),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: accentColor, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: textColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
