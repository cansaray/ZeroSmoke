import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Vsync-synchronized horizontal scrolling text widget (60/120 FPS smooth).
class MarqueeText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final double pixelsPerSecond;

  const MarqueeText({
    super.key,
    required this.text,
    required this.style,
    this.pixelsPerSecond = 26.0,
  });

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _ticker = createTicker(_onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_ticker.isActive) {
        _ticker.start();
      }
    });
  }

  void _onTick(Duration elapsed) {
    if (!_scrollController.hasClients) {
      _lastElapsed = elapsed;
      return;
    }
    final double maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) {
      _lastElapsed = elapsed;
      return;
    }

    final double dtSeconds = (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    if (dtSeconds <= 0 || dtSeconds > 0.25) return;

    final double nextOffset = _scrollController.offset + (widget.pixelsPerSecond * dtSeconds);
    if (nextOffset >= maxScroll) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.jumpTo(nextOffset);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(right: 32.0),
          child: Text(
            widget.text,
            style: widget.style,
          ),
        ),
      ),
    );
  }
}
