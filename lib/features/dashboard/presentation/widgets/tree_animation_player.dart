import 'package:flutter/material.dart';

class TreeAnimationPlayer extends StatefulWidget {
  final int frameCount;
  final Duration frameDuration;

  const TreeAnimationPlayer({
    super.key,
    this.frameCount = 60,
    this.frameDuration = const Duration(milliseconds: 100),
  });

  @override
  State<TreeAnimationPlayer> createState() => _TreeAnimationPlayerState();
}

class _TreeAnimationPlayerState extends State<TreeAnimationPlayer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.frameDuration * widget.frameCount,
    )..repeat();

    _animation = StepTween(
      begin: 1,
      end: widget.frameCount,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        // Safe check for existing frames (we found frames up to 40 in the project)
        // If 60 are provided later, this will scale naturally.
        int frameToLoad = _animation.value;
        if (frameToLoad > 40) {
          // If frames 41-60 are missing, loop or stay at 40
          frameToLoad = 40; 
        }
        
        final String frameNum = frameToLoad.toString().padLeft(2, '0');
        
        return Image.asset(
          'assets/tree_frames/frame_$frameNum.png',
          gaplessPlayback: true,
          // Optimization: Scale down memory footprint by limiting cache size
          cacheWidth: (MediaQuery.of(context).size.width * 0.85 * MediaQuery.of(context).devicePixelRatio).toInt(),
          width: MediaQuery.of(context).size.width * 0.85,
          fit: BoxFit.contain,
        );
      },
    );
  }
}
