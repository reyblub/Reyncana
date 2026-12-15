// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../core/constants/api_config.dart';
import '../../controllers/theme_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../widgets/inset_section.dart';
import '../widgets/segmented_pill.dart';

/// Reyncana 24 dp R emblem matching desain.md §1.
class ReyncanaSymbol extends StatelessWidget {
  const ReyncanaSymbol({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: colors.action,
        borderRadius: BorderRadius.circular(7),
      ),
      child: CustomPaint(painter: _RMarkPainter(colors.onAction)),
    );
  }
}

class _RMarkPainter extends CustomPainter {
  const _RMarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(7, 18)
        ..lineTo(7, 6)
        ..lineTo(12.2, 6)
        ..cubicTo(16.8, 6, 16.8, 12, 12.2, 12)
        ..lineTo(7, 12)
        ..moveTo(12.2, 12)
        ..lineTo(16.5, 17.5),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RMarkPainter oldDelegate) => oldDelegate.color != color;
}

/// Interactive Appearance & Preferences Perangkat sheet (R15).
void showAppearanceSheet(BuildContext context) {
  final themeCtrl = Get.find<ThemeController>();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Obx(() {
      final colors = sheetContext.appColors;
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 5,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: colors.textFaint,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Appearance & Preferences',
                    style: Theme.of(sheetContext).textTheme.headlineSmall,
                  ),
                ),
                if (ApiConfig.useFirebase)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      Get.toNamed<void>(Routes.profile);
                    },
                    child: const Text('Profile'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            InsetSection(
              title: 'Theme',
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SegmentedPill<ThemeMode>(
                    value: themeCtrl.themeMode.value,
                    onChanged: themeCtrl.setThemeMode,
                    options: const [
                      SegmentedOption(value: ThemeMode.system, label: 'System'),
                      SegmentedOption(value: ThemeMode.light, label: 'Light'),
                      SegmentedOption(value: ThemeMode.dark, label: 'Dark'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            InsetSection(
              title: 'Accent color',
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final key in AccentKey.values)
                        _AccentSwatch(
                          accentKey: key,
                          selected: themeCtrl.accentKey.value == key,
                          color: accentPalettes[key]!.actionFor(
                            isDark ? Brightness.dark : Brightness.light,
                          ),
                          ringColor: colors.textPrimary,
                          onTap: () => themeCtrl.setAccent(key),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            InsetSection(
              title: 'Body Map & Rest Timer',
              children: [
                InsetRow(
                  icon: Icons.accessibility_new_rounded,
                  iconTint: colors.teal,
                  title: 'Body diagram',
                  trailing: SizedBox(
                    width: 136,
                    child: SegmentedPill<String>(
                      compact: true,
                      value: themeCtrl.bodyDiagram.value,
                      onChanged: themeCtrl.setBodyDiagram,
                      options: const [
                        SegmentedOption(value: 'male', label: 'Male'),
                        SegmentedOption(value: 'female', label: 'Female'),
                      ],
                    ),
                  ),
                ),
                InsetRow(
                  icon: Icons.timer_outlined,
                  iconTint: colors.warning,
                  title: 'Automatic rest timer',
                  value: themeCtrl.restSec.value == 0
                      ? 'Off'
                      : '${themeCtrl.restSec.value} s',
                  accessory: InsetAccessory.chevron,
                  onTap: () {
                    final list = ThemeController.availableRestSeconds;
                    final nextIdx =
                        (list.indexOf(themeCtrl.restSec.value) + 1) %
                        list.length;
                    themeCtrl.setRestSec(list[nextIdx]);
                  },
                ),
              ],
            ),
          ],
        ),
      );
    }),
  );
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.accentKey,
    required this.selected,
    required this.color,
    required this.ringColor,
    required this.onTap,
  });

  final AccentKey accentKey;
  final bool selected;
  final Color color;
  final Color ringColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Accent color ${accentKey.label}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(color: ringColor, width: 2.5)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centered, width-constrained page scroll wrapper matching desain.md §2.1 & openGym.
class PageViewport extends StatelessWidget {
  const PageViewport({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalMargin = AppSpacing.pageMargin(screenWidth);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        horizontalMargin,
        AppSpacing.base,
        horizontalMargin,
        AppSpacing.lg,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}
