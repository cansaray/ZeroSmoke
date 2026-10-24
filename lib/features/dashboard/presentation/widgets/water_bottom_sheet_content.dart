import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/services/audio_service.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/water_intake_provider.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

/// Modal Bottom Sheet content for adding / subtracting water intake and configuring water reminders
class WaterBottomSheetContent extends ConsumerStatefulWidget {
  final bool isAdding;

  const WaterBottomSheetContent({
    super.key,
    required this.isAdding,
  });

  @override
  ConsumerState<WaterBottomSheetContent> createState() =>
      _WaterBottomSheetContentState();
}

class _WaterBottomSheetContentState
    extends ConsumerState<WaterBottomSheetContent> {
  late final TextEditingController _customAmountController;
  late final FocusNode _focusNode;
  bool _showSettings = false;

  @override
  void initState() {
    super.initState();
    _customAmountController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleWaterAction(int amount) async {
    HapticFeedback.mediumImpact();
    ref.read(audioServiceProvider).playWaterDropSound();

    if (widget.isAdding) {
      await ref.read(waterIntakeProvider.notifier).addWaterMl(amount);
    } else {
      await ref.read(waterIntakeProvider.notifier).subtractWaterMl(amount);
    }

    if (!mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    Navigator.of(context).pop();

    final Color accentColor = widget.isAdding ? Colors.cyanAccent : Colors.redAccent;
    final String message = widget.isAdding
        ? (l10n != null ? l10n.waterAddedMessage(amount) : "💧 $amount ml su eklendi")
        : (l10n != null ? l10n.waterSubtractedMessage(amount) : "💧 $amount ml su azaltıldı");

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            Icon(
              widget.isAdding
                  ? Icons.water_drop_rounded
                  : Icons.remove_circle_outline_rounded,
              color: accentColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: accentColor.withOpacity(0.35),
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Color actionColor = widget.isAdding ? Colors.cyanAccent : Colors.redAccent;
    final String actionTitle = widget.isAdding
        ? (l10n?.waterAdd ?? "SU EKLE")
        : (l10n?.waterSubtract ?? "SU AZALT");
    final String settingsTitle = l10n?.waterSettings ?? "SU AYARLARI";

    final currentSettings = ref.watch(waterSettingsProvider);

    return SafeArea(
      top: false,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(35),
            ),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1115).withOpacity(0.95),
                  border: Border(
                    top: BorderSide(
                      color: actionColor.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _showSettings ? settingsTitle : actionTitle,
                            style: TextStyle(
                              color: _showSettings
                                  ? Colors.white
                                  : actionColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              _showSettings
                                  ? Icons.water_drop_rounded
                                  : Icons.settings_rounded,
                              color: _showSettings
                                  ? Colors.cyanAccent
                                  : Colors.white54,
                            ),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              if (mounted) {
                                setState(() {
                                  _showSettings = !_showSettings;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (!_showSettings) ...<Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextButton(
                                onPressed: () => _handleWaterAction(200),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.08),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text("200 ml", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextButton(
                                onPressed: () => _handleWaterAction(330),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.08),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text("330 ml", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextButton(
                                onPressed: () => _handleWaterAction(500),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.08),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text("500 ml", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _customAmountController,
                                focusNode: _focusNode,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Özel miktar (ml)",
                                  hintStyle: const TextStyle(
                                      color: Colors.white38, fontSize: 14),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.05),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: actionColor,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () async {
                                final int? amount =
                                    int.tryParse(_customAmountController.text);
                                if (amount != null && amount > 0) {
                                  await _handleWaterAction(amount);
                                }
                              },
                              child: const Text("ONAYLA", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ] else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Günlük Su Hedefi",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  "${currentSettings.dailyTargetMl} ml (${(currentSettings.dailyTargetMl / 1000).toStringAsFixed(1)} L)",
                                  style: const TextStyle(
                                    color: Color(0xFF00E5FF),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline_rounded,
                                      color: Colors.white70),
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    final newTarget =
                                        (currentSettings.dailyTargetMl - 250)
                                            .clamp(1500, 5000);
                                    ref
                                        .read(waterSettingsProvider.notifier)
                                        .updateTarget(newTarget);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline_rounded,
                                      color: Colors.white70),
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    final newTarget =
                                        (currentSettings.dailyTargetMl + 250)
                                            .clamp(1500, 5000);
                                    ref
                                        .read(waterSettingsProvider.notifier)
                                        .updateTarget(newTarget);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Divider(color: Colors.white12, height: 24),

                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            "Periyodik Su Hatırlatıcı",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            "Gün içinde belirli aralıklarla su içme bildirimi gönderir",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          activeColor: const Color(0xFF00E5FF),
                          value: currentSettings.isIntervalReminderEnabled,
                          onChanged: (bool value) {
                            HapticFeedback.lightImpact();
                            ref
                                .read(waterSettingsProvider.notifier)
                                .toggleIntervalReminder(value);
                          },
                        ),

                        if (currentSettings.isIntervalReminderEnabled) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [1, 2, 3, 4].map((int hours) {
                              final bool isSelected =
                                  currentSettings.intervalHours == hours;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      ref
                                          .read(waterSettingsProvider.notifier)
                                          .updateIntervalHours(hours);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF00E5FF).withOpacity(0.2)
                                            : Colors.white.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFF00E5FF)
                                              : Colors.white10,
                                          width: isSelected ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "$hours Saatte 1",
                                          style: TextStyle(
                                            color: isSelected
                                                ? const Color(0xFF00E5FF)
                                                : Colors.white70,
                                            fontSize: 10,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],

                        const Divider(color: Colors.white12, height: 24),

                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            "Günün Sonunda Hedef Kontrolü",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            "Belirlenen saatte hedef miktar içilmediyse uyarı gönderir",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          activeColor: const Color(0xFF00E5FF),
                          value: currentSettings.isGoalCheckReminderEnabled,
                          onChanged: (bool value) {
                            HapticFeedback.lightImpact();
                            ref
                                .read(waterSettingsProvider.notifier)
                                .toggleGoalCheckReminder(value);
                          },
                        ),

                        if (currentSettings.isGoalCheckReminderEnabled) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Kontrol Saati",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  HapticFeedback.lightImpact();
                                  final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay(
                                      hour: currentSettings.goalCheckHour,
                                      minute: currentSettings.goalCheckMinute,
                                    ),
                                  );
                                  if (picked != null) {
                                    ref
                                        .read(waterSettingsProvider.notifier)
                                        .updateGoalCheckTime(
                                            picked.hour, picked.minute);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00E5FF).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF00E5FF).withOpacity(0.4),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    "${currentSettings.goalCheckHour.toString().padLeft(2, '0')}:${currentSettings.goalCheckMinute.toString().padLeft(2, '0')}",
                                    style: const TextStyle(
                                      color: Color(0xFF00E5FF),
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
