import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../core/theme.dart';

class VideoDropZone extends StatefulWidget {
  final VoidCallback onTap;
  final Color accentColor;

  const VideoDropZone({
    super.key,
    required this.onTap,
    this.accentColor = AppTheme.accentOrange,
  });

  @override
  State<VideoDropZone> createState() => _VideoDropZoneState();
}

class _VideoDropZoneState extends State<VideoDropZone>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _isHovered = true),
      onTapUp: (_) => setState(() => _isHovered = false),
      onTapCancel: () => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _DashedBorderPainter(
                color: _isHovered
                    ? widget.accentColor.withAlpha(150)
                    : AppTheme.border,
                dashLength: 8,
                gapLength: 6,
                strokeWidth: 1.5,
                borderRadius: 22,
                phase: _controller.value * 28,
              ),
              child: child,
            );
          },
          child: Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _isHovered
                  ? widget.accentColor.withAlpha(8)
                  : AppTheme.surface,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: widget.accentColor.withAlpha(18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.video_file_outlined,
                    size: 36,
                    color: widget.accentColor.withAlpha(180),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Video seç',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'MP4, MOV, AVI, MKV',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary.withAlpha(180),
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double dashLength;
  final double gapLength;
  final double strokeWidth;
  final double borderRadius;
  final double phase;

  _DashedBorderPainter({
    required this.color,
    required this.dashLength,
    required this.gapLength,
    required this.strokeWidth,
    required this.borderRadius,
    required this.phase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rect);
    final metrics = path.computeMetrics().first;
    final totalLength = metrics.length;

    double distance = phase;
    while (distance < totalLength) {
      final start = distance;
      final end = math.min(distance + dashLength, totalLength);
      final extractPath = metrics.extractPath(start, end);
      canvas.drawPath(extractPath, paint);
      distance += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.color != color;
  }
}

