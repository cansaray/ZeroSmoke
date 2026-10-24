import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/water_capsule_widget.dart';

/// Interactive 3D Flip Water Intake Card with Quick Add/Subtract Actions
class FlipWaterCard extends StatefulWidget {
  final double currentLiters;
  final double targetLiters;
  final Function(int) onAddWater;
  final Function(int) onSubtractWater;
  final VoidCallback onLongPressFront;

  const FlipWaterCard({
    super.key,
    required this.currentLiters,
    required this.targetLiters,
    required this.onAddWater,
    required this.onSubtractWater,
    required this.onLongPressFront,
  });

  @override
  State<FlipWaterCard> createState() => _FlipWaterCardState();
}

class _FlipWaterCardState extends State<FlipWaterCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleCard() {
    HapticFeedback.lightImpact();
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  void _onAction(Function action) {
    action();
    _toggleCard();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final angle = _animation.value * math.pi;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(angle);

        return Transform(
          transform: transform,
          alignment: Alignment.center,
          child: angle >= (math.pi / 2)
              ? Transform(
                  transform: Matrix4.identity()..rotateY(math.pi),
                  alignment: Alignment.center,
                  child: _buildBack(),
                )
              : _buildFront(),
        );
      },
    );
  }

  Widget _buildFront() {
    return GestureDetector(
      onTap: _toggleCard,
      onLongPress: widget.onLongPressFront,
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: WaterCapsuleWidget(
                currentLiters: widget.currentLiters,
                targetLiters: widget.targetLiters,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Icon(
                Icons.flip_camera_android_rounded,
                color: Colors.white.withOpacity(0.4),
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack() {
    return GestureDetector(
      onTap: _toggleCard,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF00E5FF).withOpacity(0.10),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: const Color(0xFF00E5FF).withOpacity(0.35),
            width: 1.2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(flex: 3, child: _buildQuickAction("200ml", 200, Icons.local_drink_rounded)),
              const SizedBox(height: 6),
              Expanded(flex: 3, child: _buildQuickAction("330ml", 330, Icons.local_cafe_rounded)),
              const SizedBox(height: 6),
              Expanded(flex: 3, child: _buildQuickAction("500ml", 500, Icons.water_drop_rounded)),
              const SizedBox(height: 6),
              Expanded(flex: 3, child: _buildQuickAction("1 L", 1000, Icons.water_rounded)),
              const SizedBox(height: 10),
              Expanded(flex: 2, child: _buildUndoAction()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(String label, int amount, IconData icon) {
    return GestureDetector(
      onTap: () => _onAction(() => widget.onAddWater(amount)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF00E5FF), size: 16),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUndoAction() {
    return GestureDetector(
      onTap: () => _onAction(() => widget.onSubtractWater(200)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.amberAccent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amberAccent.withOpacity(0.25), width: 1),
        ),
        child: const Center(
          child: Icon(Icons.undo_rounded, color: Colors.amberAccent, size: 16),
        ),
      ),
    );
  }
}
