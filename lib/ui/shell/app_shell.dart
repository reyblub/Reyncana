
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../reyncana_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../app/routes.dart';
import '../training/common.dart' show editAt;
import '../journal/journal_page.dart';
import '../log/log_page.dart';
import '../progress/progress_page.dart';
import '../today/today_page.dart';


class _TabSpec {
  const _TabSpec({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const List<_TabSpec> _tabs = [
  _TabSpec(
    label: 'Today',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  _TabSpec(
    label: 'Log',
    icon: Icons.format_list_bulleted_rounded,
    activeIcon: Icons.format_list_bulleted_rounded,
  ),
  _TabSpec(
    label: 'Progress',
    icon: Icons.bar_chart_rounded,
    activeIcon: Icons.bar_chart_rounded,
  ),
  _TabSpec(
    label: 'Journal',
    icon: Icons.calendar_today_outlined,
    activeIcon: Icons.calendar_today_rounded,
  ),
];

/// Primary 4-tab shell with a fixed bottom bar and a dedicated workout action.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final FocusNode _addButtonFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthController>();
    auth.activeTabIndex.value = widget.initialTab.clamp(0, 3);
  }

  @override
  void dispose() {
    _addButtonFocus.dispose();
    super.dispose();
  }

  Future<void> _startWorkout(BuildContext context) async {
    final c = Get.find<ReyncanaController>();
    final t = c.auth.activeTabIndex.value;
    final chosen = switch (t) {
      0 => c.chosen.value, 1 => c.logDate.value ?? AppDateUtils.todayKey(),
      3 => c.calendar.value, _ => AppDateUtils.todayKey(),
    };
    final date = AppDateUtils.isFutureDateKey(chosen) ? AppDateUtils.todayKey() : chosen;
    final plan = c.planOn(date);
    await editAt(Routes.workoutEditor, date, guide: plan?.guide,
      plannedIds: plan?.exerciseIds, planTitle: plan?.title);
    if (mounted) _addButtonFocus.requestFocus();
  }

  void _openDestinationSheet(BuildContext context, AuthController auth) {
    final colors = context.appColors;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pages',
              style: Theme.of(sheetContext).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < _tabs.length; i++)
              ListTile(
                minTileHeight: AppSpacing.minTouchTarget,
                leading: Icon(
                  _tabs[i].activeIcon,
                  color: auth.activeTabIndex.value == i
                      ? colors.action
                      : colors.textSecondary,
                ),
                title: Text(_tabs[i].label),
                trailing: auth.activeTabIndex.value == i
                    ? Icon(Icons.check_rounded, color: colors.action)
                    : null,
                onTap: () {
                  auth.activeTabIndex.value = i;
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      extendBody: false,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final index = auth.activeTabIndex.value;
          return AnimatedSwitcher(
            duration: AppMotion.resolve(context, AppMotion.fast),
            switchInCurve: AppMotion.easeOut,
            switchOutCurve: AppMotion.easeOut,
            child: switch (index) {
              1 => const LogPage(key: ValueKey('tab_log')),
              2 => const ProgressPage(key: ValueKey('tab_progress')),
              3 => const JournalPage(key: ValueKey('tab_journal')),
              _ => const TodayPage(key: ValueKey('tab_today')),
            },
          );
        }),
      ),
      bottomNavigationBar: Obx(
        () => _TrainingBar(
          selectedIndex: auth.activeTabIndex.value,
          addFocusNode: _addButtonFocus,
          onSelectTab: (idx) => auth.activeTabIndex.value = idx,
          onTapAdd: () => _startWorkout(context),
          onTapCompactMenu: () => _openDestinationSheet(context, auth),
        ),
      ),
    );
  }
}

class _TrainingBar extends StatelessWidget {
  const _TrainingBar({
    required this.selectedIndex,
    required this.addFocusNode,
    required this.onSelectTab,
    required this.onTapAdd,
    required this.onTapCompactMenu,
  });

  final int selectedIndex;
  final FocusNode addFocusNode;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onTapAdd;
  final VoidCallback onTapCompactMenu;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final compactNav = width < 320 || textScale > 1.7;

    return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.canvas,
            border: Border(
              top: BorderSide(
                color: colors.dividerSubtle,
                width: AppSpacing.hairline,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
                  child: compactNav
                      ? _buildCompactBar(colors)
                      : _buildStandardBar(colors),
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildCompactBar(AppColors colors) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onTapCompactMenu,
            icon: Icon(_tabs[selectedIndex].activeIcon, size: 18),
            label: Text('Pages: ${_tabs[selectedIndex].label}'),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton.icon(
          focusNode: addFocusNode,
          onPressed: onTapAdd,
          icon: const Icon(Icons.fitness_center_rounded),
          label: const Text('Start'),
        ),
      ],
    );
  }

  Widget _buildStandardBar(AppColors colors) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _TabButton(
            spec: _tabs[0],
            selected: selectedIndex == 0,
            onTap: () => onSelectTab(0),
          ),
        ),
        Expanded(
          child: _TabButton(
            spec: _tabs[1],
            selected: selectedIndex == 1,
            onTap: () => onSelectTab(1),
          ),
        ),
        Expanded(
          child: _CenterAddButton(focusNode: addFocusNode, onTap: onTapAdd),
        ),
        Expanded(
          child: _TabButton(
            spec: _tabs[2],
            selected: selectedIndex == 2,
            onTap: () => onSelectTab(2),
          ),
        ),
        Expanded(
          child: _TabButton(
            spec: _tabs[3],
            selected: selectedIndex == 3,
            onTap: () => onSelectTab(3),
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = selected
        ? Theme.of(context).colorScheme.primary
        : colors.textMuted;

    return Semantics(
      button: true,
      selected: selected,
      label: spec.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? spec.activeIcon : spec.icon,
                  size: 24,
                  color: tint,
                ),
                const SizedBox(height: 2),
                Text(
                  spec.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: tint,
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

class _CenterAddButton extends StatelessWidget {
  const _CenterAddButton({required this.focusNode, required this.onTap});
  final FocusNode focusNode;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(focusNode: focusNode, onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 42, height: 30,
            decoration: BoxDecoration(color: colors.action, borderRadius: BorderRadius.circular(13)),
            child: Icon(Icons.fitness_center_rounded, size: 19, color: colors.onAction)),
          const SizedBox(height: 2),
          Text('Start', style: TextStyle(color: colors.action, fontSize: 11, fontWeight: FontWeight.w600)),
        ])));
  }
}
