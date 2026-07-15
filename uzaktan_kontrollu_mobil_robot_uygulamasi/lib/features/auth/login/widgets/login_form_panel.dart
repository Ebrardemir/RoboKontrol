import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';

class LoginFormPanel extends StatefulWidget {
  const LoginFormPanel({
    super.key,
    required this.onSubmit,
    this.isLoading = false,
    this.errorText,
    this.tablet = false,
  });

  final Future<void> Function(String username, String password) onSubmit;
  final bool isLoading;
  final String? errorText;
  final bool tablet;

  @override
  State<LoginFormPanel> createState() => _LoginFormPanelState();
}

class _LoginFormPanelState extends State<LoginFormPanel> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldFill = isDark
        ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.28)
        : Theme.of(context).colorScheme.surface;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.errorText != null) ...[
            Text(
              widget.errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          TextFormField(
            controller: _usernameController,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username],
            enabled: !widget.isLoading,
            style: widget.tablet
                ? Theme.of(context).textTheme.bodyLarge
                : Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              labelText: context.l10n.loginUsernameLabel,
              prefixIcon: const Icon(Icons.person_outline_rounded),
              filled: true,
              fillColor: fieldFill,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return context.l10n.loginUsernameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            enabled: !widget.isLoading,
            style: widget.tablet
                ? Theme.of(context).textTheme.bodyLarge
                : Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              labelText: context.l10n.loginPasswordLabel,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              filled: true,
              fillColor: fieldFill,
              suffixIcon: IconButton(
                onPressed: widget.isLoading ? null : () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return context.l10n.loginPasswordRequired;
              }
              if (value.length < 4) {
                return context.l10n.loginPasswordMinLength;
              }
              return null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: widget.isLoading ? null : _submit,
            icon: widget.isLoading
                ? const SizedBox(
                    width: AppDimensions.loaderSize,
                    height: AppDimensions.loaderSize,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login_rounded),
            label: Text(
              widget.isLoading
                  ? context.l10n.loginSubmitting
                  : context.l10n.loginSubmit,
            ),
            style: FilledButton.styleFrom(
              minimumSize: Size.fromHeight(widget.tablet ? 52 : 46),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      await widget.onSubmit(
        _usernameController.text.trim(),
        _passwordController.text,
      );
    }
  }
}
