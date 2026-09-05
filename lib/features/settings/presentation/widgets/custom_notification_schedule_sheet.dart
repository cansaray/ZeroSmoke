import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/services/notification_service.dart';

class CustomNotificationScheduleSheet extends StatefulWidget {
  const CustomNotificationScheduleSheet({super.key});

  static Future<void> show(BuildContext context) {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) => const CustomNotificationScheduleSheet(),
    );
  }

  @override
  State<CustomNotificationScheduleSheet> createState() =>
      _CustomNotificationScheduleSheetState();
}

class _CustomNotificationScheduleSheetState
    extends State<CustomNotificationScheduleSheet> {
  List<TimeOfDay> _times = const <TimeOfDay>[
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 13, minute: 0),
    TimeOfDay(hour: 18, minute: 0),
    TimeOfDay(hour: 22, minute: 0),
  ];
  bool _isLoading = true;

  static const List<Map<String, dynamic>> _slotLabels = <Map<String, dynamic>>[
    {"title": "1. Sabah Hatırlatması", "icon": Icons.wb_sunny_rounded},
    {"title": "2. Öğle Hatırlatması", "icon": Icons.wb_twilight_rounded},
    {"title": "3. Akşam Hatırlatması", "icon": Icons.nights_stay_rounded},
    {"title": "4. Gece Hatırlatması", "icon": Icons.bedtime_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentTimes();
  }

  Future<void> _loadCurrentTimes() async {
    final List<TimeOfDay> current = await NotificationService.loadCustomNotificationTimes();
    if (mounted) {
      setState(() {
        _times = List<TimeOfDay>.from(current);
        _isLoading = false;
      });
    }
  }

  Future<void> _pickTimeForSlot(int index) async {
    HapticFeedback.lightImpact();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _times[index],
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00E5FF),
              surface: Color(0xFF161A20),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _times[index] = picked;
      });
    }
  }

  Future<void> _saveAndReschedule() async {
    HapticFeedback.mediumImpact();
    await NotificationService.saveCustomNotificationTimes(_times);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Bildirim saatleri güncellendi ve yeniden zamanlandı! 🎉"),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final String h = time.hour.toString().padLeft(2, '0');
    final String m = time.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0D0F12),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.alarm_rounded, color: Color(0xFF00E5FF), size: 22),
                  const SizedBox(width: 10),
                  Text(
                    "BİLDİRİM SAATLERİ",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                "Günde 4 defa mod ve irade kontrol hatırlatması almak istediğiniz saatleri ayarlayın.",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: Colors.white70,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),

              if (_isLoading)
                const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
              else
                Column(
                  children: List.generate(4, (int index) {
                    final Map<String, dynamic> labelInfo = _slotLabels[index];
                    final TimeOfDay time = _times[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => _pickTimeForSlot(index),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                labelInfo["icon"] as IconData,
                                color: const Color(0xFF00E5FF),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  labelInfo["title"] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _formatTimeOfDay(time),
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFF00E5FF),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveAndReschedule,
                  icon: const Icon(Icons.check_circle_rounded, color: Colors.black, size: 18),
                  label: Text(
                    "Saatleri Kaydet & Bildirimleri Güncelle",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
