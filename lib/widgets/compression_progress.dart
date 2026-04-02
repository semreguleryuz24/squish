import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:percent_indicator/percent_indicator.dart';
import '../core/theme.dart';

class CompressionProgress extends StatelessWidget {
  final double progress;
  final String statusText;
  final String? remainingTime;
  final VoidCallback onCancel;
  final Color accentColor;

  const CompressionProgress({
    super.key,
    required this.progress,
    this.statusText = 'İşleniyor...',
    this.remainingTime,
    required this.onCancel,
    this.accentColor = AppTheme.accentOrange,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Blurred backdrop
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              color: Colors.black.withAlpha(180),
            ),
          ),
        ),
        // Content
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppTheme.border, width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withAlpha(12),
                  blurRadius: 40,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Circular progress
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CircularPercentIndicator(
                      radius: 76,
                      lineWidth: 8,
                      percent: value.clamp(0.0, 1.0),
                      progressColor: accentColor,
                      backgroundColor: AppTheme.border,
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundWidth: 4,
                      animation: false,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(value * 100).round()}',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -1,
                            ),
                          ),
                          Text(
                            '%',
                            style: TextStyle(
                              fontSize: 14,
                              color: accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                Text(
                  statusText,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
                if (remainingTime != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    remainingTime!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(
                        color: AppTheme.border,
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: const Text(
                    'İptal',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
