// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class SegmentedOption<T> {
  const SegmentedOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Sliding-thumb segmented control adapted from openGym's `.seg` primitive.
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  final List<SegmentedOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final selectedIdx = options
        .indexWhere((option) => option.value == value)
        .clamp(0, options.length - 1);
    final trackColor = isLight
        ? const Color(0x1F767680)
        : colors.surfaceControl;
    final thumbColor = isLight ? const Color(0xFFFFFFFF) : colors.surface;
    final duration = AppMotion.resolve(context, AppMotion.medium);

    return Container(
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(9),
      ),
      padding: const EdgeInsets.all(2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = options.length;
          final cellWidth = count == 0 ? 0.0 : constraints.maxWidth / count;
          final minHeight = compact ? 34.0 : 42.0;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: AppMotion.easeOut,
                left: selectedIdx * cellWidth,
                top: 0,
                bottom: 0,
                width: cellWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: thumbColor,
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < options.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: options[i].value == value,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onChanged(options[i].value),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: minHeight),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (options[i].icon != null) ...[
                                    Icon(
                                      options[i].icon,
                                      size: compact ? 15 : 16,
                                      color: options[i].value == value
                                          ? colors.textPrimary
                                          : colors.textSecondary,
                                    ),
                                    if (options[i].label.isNotEmpty)
                                      const SizedBox(width: 4),
                                  ],
                                  if (options[i].label.isNotEmpty)
                                    Flexible(
                                      child: Text(
                                        options[i].label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: compact ? 13 : 14,
                                          fontWeight: options[i].value == value
                                              ? FontWeight.w500
                                              : FontWeight.w400,
                                          color: options[i].value == value
                                              ? colors.textPrimary
                                              : colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
