// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../widgets/inset_section.dart';

/// Email verification gate matching desain.md §L01 & PRD R01.
class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final auth = Get.find<AuthController>();
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin(width),
            vertical: AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Obx(() {
                final loading = auth.loading.value;
                final busy = auth.busy.value;
                final cooldown = auth.resendCooldownSec.value;
                final err = auth.failure.value;
                final email = auth.email.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: colors.actionSoft,
                          borderRadius: BorderRadius.circular(
                            AppRadius.control,
                          ),
                        ),
                        child: Icon(
                          Icons.mark_email_unread_outlined,
                          color: colors.action,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    Text(
                      'Check Your Email',
                      style: theme.textTheme.displaySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Open the verification link we sent to the address below, then confirm here.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    ReyncanaCard(
                      child: Row(
                        children: [
                          Icon(
                            Icons.alternate_email_rounded,
                            color: colors.action,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              email,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (err != null) ...[
                      const SizedBox(height: AppSpacing.base),
                      ReyncanaCard(
                        borderColor: colors.error,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: colors.error,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                err,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: loading ? null : auth.checkVerification,
                      child: Text(
                        loading ? 'Checking…' : 'I Verified My Email',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: (busy || cooldown > 0)
                          ? null
                          : () async {
                              final sent = await auth.resendVerification();
                              if (sent && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'A new verification link has been sent.',
                                    ),
                                  ),
                                );
                              }
                            },
                      child: Text(
                        cooldown > 0
                            ? 'Resend Link (${cooldown}s)'
                            : 'Resend Link',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: busy ? null : auth.signOut,
                      child: const Text('Use Another Account'),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
