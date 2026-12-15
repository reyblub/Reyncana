// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../widgets/inset_section.dart';

/// Password reset screen matching desain.md §L01 & PRD R01.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    final initialEmail = args is Map ? (args['email'] as String? ?? '') : '';
    _emailCtrl = TextEditingController(text: initialEmail);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = Get.find<AuthController>();
    auth.clearErrors();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await auth.sendPasswordReset(_emailCtrl.text);
    if (ok && mounted) {
      setState(() => _sent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final auth = Get.find<AuthController>();
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin(width),
            vertical: AppSpacing.base,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Obx(() {
                  final loading = auth.loading.value;
                  final err = auth.failure.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Reset Password',
                        style: theme.textTheme.displaySmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Enter your email to receive a password reset link.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Email', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      TextFormField(
                        controller: _emailCtrl,
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          hintText: 'name@example.com',
                        ),
                        validator: AppValidators.validateEmail,
                      ),
                      const SizedBox(height: AppSpacing.base),
                      if (err != null) ...[
                        ReyncanaCard(
                          borderColor: colors.error,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            err,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.error,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),
                      ],
                      if (_sent) ...[
                        ReyncanaCard(
                          borderColor: colors.success,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                color: colors.success,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'If this email is registered, check your inbox for a password reset link.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),
                      ],
                      FilledButton(
                        onPressed: loading ? null : _submit,
                        child: Text(
                          loading ? 'Sending…' : 'Send Reset Link',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: loading ? null : () => Get.back<void>(),
                        child: const Text('Back to Sign In'),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
