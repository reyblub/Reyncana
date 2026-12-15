// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../widgets/inset_section.dart';
import '../widgets/segmented_pill.dart';

/// Profile & device appearance settings matching desain.md §L01 & openGym Settings.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final themeCtrl = Get.find<ThemeController>();
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Obx(() {
          final colors = context.appColors;
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final name = auth.displayName.value;
          final email = auth.email.value;
          final verified = auth.emailVerified.value;
          final tz = auth.calendarTimeZone.value;
          final initials = auth.initials;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageMargin(width),
              AppSpacing.sm,
              AppSpacing.pageMargin(width),
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ReyncanaCard(
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: colors.actionSoft,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initials,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: colors.action,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.base),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name.isEmpty ? 'Reyncana User' : name,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  email,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        (verified
                                                ? colors.success
                                                : colors.warning)
                                            .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: Text(
                                    verified
                                        ? 'Email verified'
                                        : 'Unverified',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: verified
                                          ? colors.success
                                          : colors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    InsetSection(
                      title: 'Account',
                      children: [
                        InsetRow(
                          icon: Icons.badge_outlined,
                          iconTint: colors.action,
                          title: 'Edit Name',
                          value: name,
                          accessory: InsetAccessory.chevron,
                          onTap: () => _showEditNameSheet(context, auth, name),
                        ),
                        InsetRow(
                          icon: Icons.alternate_email_rounded,
                          iconTint: colors.chartBlue,
                          title: 'Email',
                          value: email,
                        ),
                        InsetRow(
                          icon: Icons.verified_user_outlined,
                          iconTint: colors.success,
                          title: 'Verification status',
                          value: verified ? 'Verified' : 'Pending',
                        ),
                        InsetRow(
                          icon: Icons.public_rounded,
                          iconTint: colors.indigo,
                          title: 'Calendar time zone',
                          value: tz,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    InsetSection(
                      title: 'Appearance',
                      footer: 'Theme, accent, body diagram and rest timer settings are saved on this device.',
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Theme (${themeCtrl.themeModeLabel})',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SegmentedPill<ThemeMode>(
                                value: themeCtrl.themeMode.value,
                                onChanged: themeCtrl.setThemeMode,
                                options: const [
                                  SegmentedOption(
                                    value: ThemeMode.system,
                                    label: 'System',
                                  ),
                                  SegmentedOption(
                                    value: ThemeMode.light,
                                    label: 'Light',
                                  ),
                                  SegmentedOption(
                                    value: ThemeMode.dark,
                                    label: 'Dark',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Accent color',
                                style: theme.textTheme.bodyLarge,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  for (final key in AccentKey.values)
                                    Semantics(
                                      button: true,
                                      selected:
                                          themeCtrl.accentKey.value == key,
                                      label: 'Accent color ${key.label}',
                                      child: InkWell(
                                        onTap: () => themeCtrl.setAccent(key),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        child: SizedBox(
                                          width: AppSpacing.minTouchTarget,
                                          height: AppSpacing.minTouchTarget,
                                          child: Center(
                                            child: Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                color: accentPalettes[key]!
                                                    .actionFor(
                                                      isDark
                                                          ? Brightness.dark
                                                          : Brightness.light,
                                                    ),
                                                shape: BoxShape.circle,
                                                border:
                                                    themeCtrl.accentKey.value ==
                                                        key
                                                    ? Border.all(
                                                        color:
                                                            colors.textPrimary,
                                                        width: 2.5,
                                                      )
                                                    : null,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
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
                                SegmentedOption(
                                  value: 'female',
                                  label: 'Female',
                                ),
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
                              : '${themeCtrl.restSec.value}s',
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
                    const SizedBox(height: AppSpacing.lg),
                    InsetSection(
                      children: [
                        InsetRow(
                          icon: Icons.logout_rounded,
                          iconTint: colors.error,
                          title: 'Sign Out',
                          danger: true,
                          enabled: !auth.busy.value,
                          onTap: () => _confirmSignOut(context, auth),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Future<void> _showEditNameSheet(
    BuildContext context,
    AuthController auth,
    String currentName,
  ) async {
    final ctrl = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final insetBottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, 24 + insetBottom),
          child: Form(
            key: formKey,
            child: Obx(() {
              final saving = auth.busy.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Edit Display Name',
                    style: Theme.of(sheetContext).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  TextFormField(
                    controller: ctrl,
                    enabled: !saving,
                    maxLength: 60,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      counterText: '',
                    ),
                    validator: AppValidators.validateDisplayName,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  FilledButton(
                    onPressed: saving
                        ? null
                        : () async {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            final ok = await auth.updateDisplayName(ctrl.text);
                            if (ok && sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                            }
                          },
                    child: Text(saving ? 'Saving…' : 'Save Name'),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
    ctrl.dispose();
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    AuthController auth,
  ) async {
    final colors = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your records will be hidden until you sign back in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await auth.signOut();
    }
  }
}
