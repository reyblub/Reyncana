// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum InsetAccessory { none, chevron, check }

/// openGym-style card container using neutral surface fill and 14 dp radius.
class ReyncanaCard extends StatelessWidget {
  const ReyncanaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.base),
    this.margin,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(
        color: borderColor ?? colors.dividerSubtle,
        width: borderColor == null ? 0.5 : 1.2,
      ),
    );
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                splashColor: colors.surfaceRaised.withValues(alpha: 0.45),
                highlightColor: colors.surfaceRaised.withValues(alpha: 0.65),
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

/// Inset-grouped list section with caption header, hairline-separated rows, and footer.
class InsetSection extends StatelessWidget {
  const InsetSection({
    super.key,
    this.title,
    this.footer,
    required this.children,
  });

  final String? title;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 7),
            child: Semantics(
              header: true,
              child: Text(
                title!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _interleaveHairlines(children, colors.divider),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 7, 4, 0),
            child: Text(
              footer!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                color: colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _interleaveHairlines(List<Widget> items, Color dividerColor) {
    if (items.length <= 1) return items;
    final out = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      out.add(items[i]);
      if (i < items.length - 1) {
        final prev = items[i];
        final next = items[i + 1];
        final inset =
            (prev is InsetRow && prev.icon != null) &&
                (next is InsetRow && next.icon != null)
            ? AppSpacing.listIconInset
            : 14.0;
        out.add(
          Padding(
            padding: EdgeInsets.only(left: inset),
            child: Divider(
              height: AppSpacing.hairline,
              thickness: AppSpacing.hairline,
              color: dividerColor,
            ),
          ),
        );
      }
    }
    return out;
  }
}

/// Single row inside [InsetSection] with >= 48 dp touch height and optional 29x29 icon badge.
class InsetRow extends StatefulWidget {
  const InsetRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.icon,
    this.iconTint,
    this.trailing,
    this.accessory = InsetAccessory.none,
    this.onTap,
    this.danger = false,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final IconData? icon;
  final Color? iconTint;
  final Widget? trailing;
  final InsetAccessory accessory;
  final VoidCallback? onTap;
  final bool danger;
  final bool enabled;

  @override
  State<InsetRow> createState() => _InsetRowState();
}

class _InsetRowState extends State<InsetRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final canTap = widget.enabled && widget.onTap != null;
    final titleColor = !widget.enabled
        ? colors.textMuted
        : widget.danger
        ? colors.error
        : colors.textPrimary;

    final rowContent = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            if (widget.icon != null) ...[
              Container(
                width: 29,
                height: 29,
                decoration: BoxDecoration(
                  color: widget.enabled
                      ? (widget.iconTint ?? colors.action)
                      : colors.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppRadius.iconBadge),
                ),
                child: Icon(
                  widget.icon,
                  size: 17,
                  color: widget.enabled ? Colors.white : colors.textMuted,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 16.5,
                      height: 1.25,
                      color: titleColor,
                    ),
                  ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        height: 1.3,
                        color: widget.enabled
                            ? colors.textSecondary
                            : colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.trailing != null) ...[
              const SizedBox(width: AppSpacing.sm),
              widget.trailing!,
            ],
            if (widget.value != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                widget.value!,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (widget.accessory == InsetAccessory.chevron) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: widget.enabled ? colors.textMuted : colors.textFaint,
              ),
            ],
            if (widget.accessory == InsetAccessory.check) ...[
              const SizedBox(width: 6),
              Icon(Icons.check_rounded, size: 20, color: colors.action),
            ],
          ],
        ),
      ),
    );

    if (!canTap) return rowContent;

    return Semantics(
      button: true,
      enabled: widget.enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.fast),
          curve: AppMotion.easeOut,
          color: _pressed ? colors.surfaceRaised : Colors.transparent,
          child: rowContent,
        ),
      ),
    );
  }
}
