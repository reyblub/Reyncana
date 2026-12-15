import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/records.dart';
import '../reyncana_controller.dart';

class ReyncanaBar extends StatelessWidget implements PreferredSizeWidget {
  const ReyncanaBar({
    super.key,
    required this.controller,
    required this.title,
    this.brand = false,
  });

  final ReyncanaController controller;
  final String title;
  final bool brand;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return AppBar(
      toolbarHeight: preferredSize.height,
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      titleSpacing: brand ? 16 : null,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (brand) ...[const ReyncanaMark(), const SizedBox(width: 10)],
          Flexible(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
          onPressed: () => controller.toggleTheme(theme.brightness),
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class ReyncanaMark extends StatelessWidget {
  const ReyncanaMark({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 35,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(9),
        ),
        child: CustomPaint(painter: _MarkPainter(colors.onPrimary)),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 35, size.height / 35);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(10, 25)
        ..lineTo(10, 9)
        ..lineTo(17, 9)
        ..cubicTo(24, 9, 24, 17, 17, 17)
        ..lineTo(10, 17)
        ..moveTo(17, 17)
        ..lineTo(23, 24)
        ..lineTo(28, 19),
      pen,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => oldDelegate.color != color;
}

class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required this.children,
    this.onRefresh,
    this.controller,
  });
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
    return onRefresh == null
        ? body
        : RefreshIndicator(onRefresh: onRefresh!, child: body);
  }
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colors.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class EmptyActivity extends StatelessWidget {
  const EmptyActivity({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 30, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (message != null) ...[const SizedBox(height: 6), Text(message!)],
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    );
  }
}

class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          message!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.saving,
    required this.label,
    required this.onPressed,
  });
  final bool saving;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: saving ? null : onPressed,
    child: saving
        ? const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Text('Saving…'),
            ],
          )
        : Text(label),
  );
}

InputDecoration fieldDecoration(String label, {String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      counterText: '',
      border: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );

Future<DateTime?> pickActivityDate(BuildContext context, DateTime date) {
  final currentYear = DateTime.now().year;
  return showDatePicker(
    context: context,
    initialDate: date,
    firstDate: DateTime(math.min(1900, date.year)),
    lastDate: DateTime(math.max(currentYear + 2, date.year), 12, 31),
    helpText: 'Choose date',
  );
}

class ActivityDateButton extends StatelessWidget {
  const ActivityDateButton({
    super.key,
    required this.date,
    required this.onChanged,
    required this.enabled,
  });
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: OutlinedButton.icon(
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Text('${dayLabel(date, weekday: true)} ${date.year}'),
      onPressed: enabled
          ? () async {
              final selected = await pickActivityDate(context, date);
              if (selected != null && context.mounted) onChanged(selected);
            }
          : null,
    ),
  );
}

class WordReveal extends StatefulWidget {
  const WordReveal({
    super.key,
    required this.text,
    this.style,
    this.visible = true,
  });
  final String text;
  final TextStyle? style;
  final bool visible;

  @override
  State<WordReveal> createState() => _WordRevealState();
}

class _WordRevealState extends State<WordReveal>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 410),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _show();
  }

  @override
  void didUpdateWidget(WordReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) _show();
  }

  void _show() {
    if (!widget.visible) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 1;
    } else if (_animation.isDismissed) {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.text.split(' ');
    return Semantics(
      header: true,
      label: widget.text,
      excludeSemantics: true,
      child: Wrap(
        spacing: 7,
        runSpacing: 3,
        children: [
          for (var index = 0; index < words.length; index++)
            AnimatedBuilder(
              animation: _animation,
              child: Text(words[index], style: widget.style),
              builder: (context, child) {
                final delay = math.min(index * .1, .4);
                final time = ((_animation.value - delay) / (1 - delay))
                    .clamp(0.0, 1.0)
                    .toDouble();
                final progress = Curves.easeOutCubic.transform(time);
                return Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    offset: Offset(0, (1 - progress) * 8),
                    child: child,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class EnterPanel extends StatelessWidget {
  const EnterPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
    child: child,
    builder: (context, progress, child) => Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(0, 8 * (1 - progress)),
        child: child,
      ),
    ),
  );
}
