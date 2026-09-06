import 'package:flutter/widgets.dart';

/// Automated Memory Watchdog clearing stale image caches on OS low-memory warnings
class MemoryCleanupGuard with WidgetsBindingObserver {
  static final MemoryCleanupGuard instance = MemoryCleanupGuard._();

  MemoryCleanupGuard._();

  void initialize() {
    WidgetsBinding.instance.addObserver(this);
    // Configure global image cache boundaries to prevent OOM
    PaintingBinding.instance.imageCache.maximumSize = 100;
    PaintingBinding.instance.imageCache.maximumSizeBytes = 50 * 1024 * 1024; // 50 MB max
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didHaveMemoryPressure() {
    super.didHaveMemoryPressure();
    purgeStaleMemory();
  }

  /// Clears inactive cached image streams and flushes memory footprint
  void purgeStaleMemory() {
    try {
      final ImageCache cache = PaintingBinding.instance.imageCache;
      cache.clear();
      cache.clearLiveImages();
    } catch (_) {
      // Ignore cleanup errors
    }
  }
}
