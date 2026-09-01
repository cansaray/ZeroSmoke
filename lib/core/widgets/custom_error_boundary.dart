import 'package:flutter/material.dart';
import 'shimmer_loading.dart';

class CustomErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget? skeleton;
  final String? debugLabel;

  const CustomErrorBoundary({
    super.key,
    required this.child,
    this.skeleton,
    this.debugLabel,
  });

  @override
  State<CustomErrorBoundary> createState() => _CustomErrorBoundaryState();
}

class _CustomErrorBoundaryState extends State<CustomErrorBoundary> {
  bool _hasError = false;

  @override
  void didUpdateWidget(CustomErrorBoundary oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset error state if the child changes (e.g. during navigation)
    if (widget.child != oldWidget.child) {
      _hasError = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return widget.skeleton ?? _buildDefaultSkeleton();
    }

    ErrorWidget.builder = (FlutterErrorDetails details) {
      debugPrint("Error caught in Boundary [${widget.debugLabel}]: ${details.exception}");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hasError) {
          setState(() => _hasError = true);
        }
      });
      return widget.skeleton ?? _buildDefaultSkeleton();
    };

    return widget.child;
  }

  Widget _buildDefaultSkeleton() {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerLoading(width: double.infinity, height: 200, borderRadius: 24),
            SizedBox(height: 16),
            ShimmerLoading(width: 150, height: 24),
            SizedBox(height: 16),
            ShimmerLoading(width: double.infinity, height: 100),
          ],
        ),
      ),
    );
  }
}

extension AsyncValueUI on Widget {
  Widget withErrorBoundary({Widget? skeleton, String? label}) {
    return CustomErrorBoundary(
      skeleton: skeleton,
      debugLabel: label,
      child: this,
    );
  }
}
