// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../shell/app_header.dart';
import '../widgets/inset_section.dart';

/// Registration screen matching desain.md §L01 and PRD R01.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = Get.find<AuthController>();
    auth.clearErrors();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await auth.signUp(
      displayNameInput: _nameCtrl.text,
      emailInput: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final auth = Get.find<AuthController>();
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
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
                      const Row(
                        children: [
                          ReyncanaSymbol(),
                          SizedBox(width: AppSpacing.sm),
                          Text(
                            'Reyncana',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Text('Create Account', style: theme.textTheme.displaySmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Create an account for your workouts and personal journal.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Display name', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      TextFormField(
                        controller: _nameCtrl,
                        enabled: !loading,
                        maxLength: 60,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'Your name',
                          counterText: '',
                        ),
                        validator: AppValidators.validateDisplayName,
                      ),
                      const SizedBox(height: AppSpacing.base),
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
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: 'At least 8 characters',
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
                        validator: AppValidators.validatePassword,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Use at least 8 characters.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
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
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.error,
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
                        child: Text(loading ? 'Creating account…' : 'Create Account'),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account?',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: loading ? null : () => Get.back<void>(),
                            child: const Text('Sign In'),
                          ),
                        ],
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
