// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/number_format.dart';

/// openGym-inspired `[-] numeric input [+]` stepper supporting comma & dot decimals.
class StepperField extends StatelessWidget {
  const StepperField({
    super.key,
    required this.controller,
    required this.onStep,
    this.onChanged,
    this.label,
    this.hint,
    this.unit,
    this.decimal = false,
    this.enabled = true,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
    this.decreaseTooltip = 'Decrease',
    this.increaseTooltip = 'Add',
  });

  final TextEditingController controller;
  final ValueChanged<int> onStep;
  final ValueChanged<String>? onChanged;
  final String? label;
  final String? hint;
  final String? unit;
  final bool decimal;
  final bool enabled;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final String decreaseTooltip;
  final String increaseTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final input = Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: decreaseTooltip,
            enabled: enabled,
            onPressed: () => onStep(-1),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: enabled,
                    textAlign: TextAlign.center,
                    textInputAction: textInputAction,
                    onSubmitted: onSubmitted,
                    onChanged: onChanged,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: decimal,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
                      ),
                    ],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                      fontFeatures: AppTypography.tabular,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      hintText: hint,
                      hintStyle: TextStyle(color: colors.textMuted),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                if (unit != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      unit!,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: increaseTooltip,
            enabled: enabled,
            onPressed: () => onStep(1),
          ),
        ],
      ),
    );

    if (label == null) return input;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        const SizedBox(height: 6),
        input,
      ],
    );
  }

  /// Convenience helper for stepping numeric strings cleanly.
  static String stepText(
    String current,
    int direction, {
    double delta = 1,
    double min = 0,
    double max = 9999.99,
    bool decimal = false,
  }) {
    final parsed = decimal
        ? (AppNumberFormat.parseDecimalInput(current, maxDecimals: 2) ?? 0)
        : (AppNumberFormat.parseIntInput(current)?.toDouble() ?? 0);
    final next = (parsed + direction * delta).clamp(min, max).toDouble();
    if (!decimal) return next.round().toString();
    return AppNumberFormat.formatDecimal(next, maxDecimals: 2);
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 36,
          height: AppSpacing.minTouchTarget,
          child: Icon(
            icon,
            size: 18,
            color: enabled ? colors.textPrimary : colors.textMuted,
          ),
        ),
      ),
    );
  }
}
