// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../shell/app_header.dart';
import '../widgets/inset_section.dart';

/// Sign-in screen matching desain.md §L01 and openGym neutral-surface styling.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = Get.find<AuthController>();
    auth.clearErrors();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await auth.signIn(
      emailInput: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final auth = Get.find<AuthController>();
    final themeCtrl = Get.find<ThemeController>();
    final brightness = theme.brightness;
    final isDark = brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const ReyncanaSymbol(),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Reyncana',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Semantics(
                          button: true,
                          label: isDark
                              ? 'Switch to light mode'
                              : 'Switch to dark mode',
                          child: IconButton(
                            tooltip: isDark
                                ? 'Switch to light mode'
                                : 'Switch to dark mode',
                            onPressed: () => themeCtrl.toggleTheme(brightness),
                            icon: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: colors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isDark
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 18,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Sign In', style: theme.textTheme.displaySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Sign in to access your workouts, progress and journal.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Obx(() {
                      final loading = auth.loading.value;
                      final err = auth.failure.value;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Email', style: theme.textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          TextFormField(
                            controller: _emailCtrl,
                            enabled: !loading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              hintText: 'name@example.com',
                            ),
                            validator: AppValidators.validateEmail,
                          ),
                          const SizedBox(height: AppSpacing.base),
                          Text('Password', style: theme.textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          TextFormField(
                            controller: _passwordCtrl,
                            enabled: !loading,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              suffixIcon: Semantics(
                                button: true,
                                label: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                child: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            validator: (v) => AppValidators.validatePassword(
                              v,
                              requireMinLength: false,
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: loading
                                  ? null
                                  : () {
                                      auth.clearErrors();
                                      Get.toNamed<void>(
                                        Routes.forgotPassword,
                                        arguments: {
                                          'email': _emailCtrl.text.trim(),
                                        },
                                      );
                                    },
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          if (err != null) ...[
                            ReyncanaCard(
                              borderColor: colors.error,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    color: colors.error,
                                    size: 20,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      err,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: colors.error),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.base),
                          ] else
                            const SizedBox(height: AppSpacing.sm),
                          FilledButton(
                            onPressed: loading ? null : _submit,
                            child: Text(loading ? 'Signing in…' : 'Sign In'),
                          ),
                          const SizedBox(height: AppSpacing.base),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'New to Reyncana?',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: loading
                                    ? null
                                    : () {
                                        auth.clearErrors();
                                        Get.toNamed<void>(Routes.register);
                                      },
                                child: const Text('Create Account'),
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
