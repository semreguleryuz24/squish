import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/ffmpeg_service.dart';

class QualitySelector extends StatelessWidget {
  final String selectedPreset;
  final ValueChanged<String> onChanged;

  const QualitySelector({
    super.key,
    required this.selectedPreset,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: FfmpegService.presets.entries.map((entry) {
        final key = entry.key;
        final preset = entry.value;
        final isSelected = key == selectedPreset;

        Color accentColor;
        IconData icon;
        switch (key) {
          case 'low':
            accentColor = AppTheme.accentGreen;
            icon = Icons.signal_cellular_alt_1_bar;
            break;
          case 'medium':
            accentColor = AppTheme.accentBlue;
            icon = Icons.signal_cellular_alt_2_bar;
            break;
          case 'high':
            accentColor = AppTheme.accentOrange;
            icon = Icons.signal_cellular_alt;
            break;
          default:
            accentColor = AppTheme.accentOrange;
            icon = Icons.settings;
        }

        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              margin: EdgeInsets.only(
                right: key != 'high' ? 10 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? accentColor.withAlpha(18)
                    : AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? accentColor.withAlpha(120)
                      : AppTheme.border,
                  width: isSelected ? 1.5 : 0.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: accentColor.withAlpha(15),
                          blurRadius: 16,
                          spreadRadius: -2,
                        )
                      ]
                    : [],
              ),
              child: Column(
                children: [
                  Icon(
                    icon,
                    color: isSelected ? accentColor : AppTheme.textTertiary,
                    size: 24,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    preset['label'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '~%${((preset['estimatedReduction'] as double) * 100).round()}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? accentColor
                          : AppTheme.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
