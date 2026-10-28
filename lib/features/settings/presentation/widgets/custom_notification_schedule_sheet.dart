import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/services/notification_service.dart';

class Timeline24Painter extends CustomPainter {
  final List<TimeOfDay> times;
  final Color nodeColor;
  final int? activeNodeIndex;
  final double bounceScale;

  Timeline24Painter({
    required this.times,
    required this.nodeColor,
    this.activeNodeIndex,
    this.bounceScale = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double lineY = size.height * 0.4;

    final Paint linePaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final Paint activeTrackPaint = Paint()
      ..color = nodeColor.withValues(alpha: 0.35)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final Paint nodeGlowPaint = Paint()
      ..color = nodeColor.withValues(alpha: 0.50)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final Paint nodePaint = Paint()..color = nodeColor;

    // Base timeline track
    canvas.drawLine(Offset(0, lineY), Offset(size.width, lineY), linePaint);

    // Convert times to normalized x coordinates [0.0 .. size.width]
    final List<double> xPoints = times.map((TimeOfDay t) {
      final int totalMinutes = t.hour * 60 + t.minute;
      return (totalMinutes / 1440.0) * size.width;
    }).toList();

    final List<double> sortedXPoints = List<double>.from(xPoints)..sort();

    // Shaded active windows between node markers
    if (sortedXPoints.length >= 2) {
      for (int i = 0; i < sortedXPoints.length - 1; i++) {
        canvas.drawLine(
          Offset(sortedXPoints[i], lineY),
          Offset(sortedXPoints[i + 1], lineY),
          activeTrackPaint,
        );
      }
    }

    // Node markers with Elastic Bounce Animation
    for (int i = 0; i < xPoints.length; i++) {
      final double x = xPoints[i];
      final bool isActive = i == activeNodeIndex;
      final double scale = isActive ? bounceScale : 1.0;

      canvas.drawCircle(Offset(x, lineY), 7.0 * scale, nodeGlowPaint);
      canvas.drawCircle(Offset(x, lineY), 4.5 * scale, nodePaint);
      canvas.drawCircle(Offset(x, lineY), 2.0 * scale, Paint()..color = Colors.black);
    }
  }

  @override
  bool shouldRepaint(covariant Timeline24Painter oldDelegate) {
    return oldDelegate.times != times ||
        oldDelegate.nodeColor != nodeColor ||
        oldDelegate.activeNodeIndex != activeNodeIndex ||
        oldDelegate.bounceScale != bounceScale;
  }
}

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
    extends State<CustomNotificationScheduleSheet>
    with SingleTickerProviderStateMixin {
  List<TimeOfDay> _times = const <TimeOfDay>[
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 13, minute: 0),
    TimeOfDay(hour: 18, minute: 0),
    TimeOfDay(hour: 22, minute: 0),
  ];
  bool _isLoading = true;
  int? _activeDragNodeIndex;
  bool _hasSnappedCurrentDrag = false;

  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnimation;

  static const List<Map<String, dynamic>> _slotLabels = <Map<String, dynamic>>[
    {"title": "1. Sabah Hatırlatması", "icon": Icons.wb_sunny_rounded},
    {"title": "2. Öğle Hatırlatması", "icon": Icons.wb_twilight_rounded},
    {"title": "3. Akşam Hatırlatması", "icon": Icons.nights_stay_rounded},
    {"title": "4. Gece Hatırlatması", "icon": Icons.bedtime_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _bounceAnimation = Tween<double>(begin: 1.25, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    _loadCurrentTimes();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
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

  void _handleTimelineDragUpdate(DragUpdateDetails details, double width) {
    if (width <= 0) return;

    final double localX = details.localPosition.dx.clamp(0.0, width);
    final int rawMinutes = ((localX / width) * 1440.0).round().clamp(0, 1439);

    if (_activeDragNodeIndex == null) {
      int closestIdx = 0;
      double minDiff = 1440.0;
      for (int i = 0; i < _times.length; i++) {
        final int nodeM = _times[i].hour * 60 + _times[i].minute;
        final double diff = (nodeM - rawMinutes).abs().toDouble();
        if (diff < minDiff) {
          minDiff = diff;
          closestIdx = i;
        }
      }
      _activeDragNodeIndex = closestIdx;
    }

    final int nodeIdx = _activeDragNodeIndex!;

    final int minM = nodeIdx > 0
        ? (_times[nodeIdx - 1].hour * 60 + _times[nodeIdx - 1].minute + 15)
        : 0;
    final int maxM = nodeIdx < _times.length - 1
        ? (_times[nodeIdx + 1].hour * 60 + _times[nodeIdx + 1].minute - 15)
        : 1439;

    int targetM = rawMinutes.clamp(minM, maxM);

    // Magnetic Snapping Threshold (+/- 8 minutes proximity to 30-min marks)
    final int snapM = (targetM / 30.0).round() * 30;
    if ((targetM - snapM).abs() <= 8 && snapM >= minM && snapM <= maxM) {
      if (!_hasSnappedCurrentDrag) {
        _hasSnappedCurrentDrag = true;
        HapticFeedback.selectionClick();
        _bounceController.forward(from: 0.0);
      }
      targetM = snapM;
    } else {
      _hasSnappedCurrentDrag = false;
    }

    final int newHour = (targetM ~/ 60).clamp(0, 23);
    final int newMinute = (targetM % 60).clamp(0, 59);

    setState(() {
      _times[nodeIdx] = TimeOfDay(hour: newHour, minute: newMinute);
    });
  }

  void _handleTimelineDragEnd(DragEndDetails details) {
    _activeDragNodeIndex = null;
    _hasSnappedCurrentDrag = false;
  }

  Future<void> _syncWithAlarmClock() async {
    HapticFeedback.mediumImpact();
    // 15 minutes after estimated waking alarm (07:00 + 15m = 07:15)
    const TimeOfDay syncedTime = TimeOfDay(hour: 7, minute: 15);
    setState(() {
      _times[0] = syncedTime;
    });
    final String langCode = Localizations.localeOf(context).languageCode;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(DynamicTranslations.get(langCode, 'notification_morning_synced')),
        backgroundColor: const Color(0xFF00D4FF),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
              primary: Color(0xFF00D4FF),
              surface: Color(0xFF0B0E14),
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
      final String langCode = Localizations.localeOf(context).languageCode;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(DynamicTranslations.get(langCode, 'notification_times_updated')),
          backgroundColor: const Color(0xFF10B981),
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

  Widget _build24HourTimelineBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                "24 SAATLİK BİLDİRİM ÇİZGİSİ",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF00D4FF),
                  letterSpacing: 1.0,
                ),
              ),
              InkWell(
                onTap: _syncWithAlarmClock,
                child: Text(
                  "Alarm Eşitle (+15 Dk)",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFFF9F1C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return GestureDetector(
                onHorizontalDragUpdate: (details) => _handleTimelineDragUpdate(details, constraints.maxWidth),
                onHorizontalDragEnd: _handleTimelineDragEnd,
                child: AnimatedBuilder(
                  animation: _bounceAnimation,
                  builder: (BuildContext context, Widget? child) {
                    return SizedBox(
                      height: 28,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: Timeline24Painter(
                          times: _times,
                          nodeColor: const Color(0xFF00D4FF),
                          activeNodeIndex: _activeDragNodeIndex,
                          bounceScale: _bounceAnimation.value,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text("00:00", style: TextStyle(fontSize: 9, color: Color(0xFF8E9EB5))),
              Text("06:00", style: TextStyle(fontSize: 9, color: Color(0xFF8E9EB5))),
              Text("12:00", style: TextStyle(fontSize: 9, color: Color(0xFF8E9EB5))),
              Text("18:00", style: TextStyle(fontSize: 9, color: Color(0xFF8E9EB5))),
              Text("24:00", style: TextStyle(fontSize: 9, color: Color(0xFF8E9EB5))),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0B0E14).withValues(alpha: 0.80),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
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
                  const Icon(Icons.alarm_rounded, color: Color(0xFF00D4FF), size: 22),
                  const SizedBox(width: 10),
                  Text(
                    "BİLDİRİM SAATLERİ",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
                  color: const Color(0xFF8E9EB5),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),

              // Interactive Horizontal 24-Hour Timeline Bar
              _build24HourTimelineBar(),

              const SizedBox(height: 18),

              if (_isLoading)
                const Center(child: CircularProgressIndicator(color: Color(0xFF00D4FF)))
              else
                Column(
                  children: List.generate(4, (int index) {
                    final Map<String, dynamic> labelInfo = _slotLabels[index];
                    final TimeOfDay time = _times[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => _pickTimeForSlot(index),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFF334155),
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                labelInfo["icon"] as IconData,
                                color: const Color(0xFF00D4FF),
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
                                  color: const Color(0xFF00D4FF).withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFF00D4FF), width: 0.8),
                                ),
                                child: Text(
                                  _formatTimeOfDay(time),
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF00D4FF),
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
                  icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF00D4FF), size: 18),
                  label: Text(
                    "Saatleri Kaydet & Bildirimleri Güncelle",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00D4FF),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFF00D4FF)),
                    ),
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
