import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/custom_app_bar.dart';

/// Transparent persistent header for Biological Healing screen
class HealthGainsHeader extends SliverPersistentHeaderDelegate {
  final int completedCount;
  final double avgProgress;
  final VoidCallback onStatsTap;

  HealthGainsHeader({
    required this.completedCount,
    required this.avgProgress,
    required this.onStatsTap,
  });

  @override
  double get minExtent => kToolbarHeight + 65;
  @override
  double get maxExtent => kToolbarHeight + 65;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: onStatsTap,
        child: CustomAppBar(
          title: "BİYOLOJİK İYİLEŞME",
          subtitle: "$completedCount KAZANIM | %${(avgProgress * 100).toInt()} İYİLEŞME",
          subtitleStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 10,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
          titleStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant HealthGainsHeader oldDelegate) {
    return oldDelegate.completedCount != completedCount ||
           oldDelegate.avgProgress != avgProgress;
  }
}
