import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../application/change_password_controller.dart';
import '../application/reset_password_controller.dart' show passwordsDifferCode;
import 'auth_scaffold.dart';
import 'password_field.dart';

/// The Security tab of SCR-07 (UC-07, BR-02); the admin account (T-162)
/// will use it too. The form's state and the call are
/// [ChangePasswordController]'s.
class ChangePasswordForm extends ConsumerStatefulWidget {
  const ChangePasswordForm({super.key});

  @override
  ConsumerState<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends ConsumerState<ChangePasswordForm> {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final changed = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(
          current: _current.text,
          password: _password.text,
          confirm: _confirm.text,
        );
    if (!changed || !mounted) return;
    _current.clear();
    _password.clear();
    _confirm.clear();
    setState(() {});
    messenger.showSnackBar(SnackBar(content: Text(l.msg14)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(changePasswordControllerProvider);

    String? fieldError(String field, String label) =>
        switch (state.fieldErrors[field]) {
          null => null,
          passwordsDifferCode => l.authPasswordsDiffer,
          final code => messageText(l, code, field: label),
        };

    return AutofillGroup(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(l.profileSecurityTitle, style: text.titleMedium),
          const SizedBox(height: 4),
          Text(
            l.profileSecuritySubtitle,
            style: text.bodySmall?.copyWith(color: context.cp.muted),
          ),
          const SizedBox(height: 16),
          if (state.failure case final failure?)
            FormBanner(message: failureText(l, failure)),
          PasswordField(
            key: const Key('security-current'),
            controller: _current,
            label: l.profileCurrentPasswordLabel,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.next,
            errorText: fieldError(
              'currentPassword',
              l.profileCurrentPasswordField,
            ),
          ),
          const SizedBox(height: 16),
          PasswordField(
            key: const Key('security-new'),
            controller: _password,
            label: l.authNewPasswordLabel,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.next,
            errorText: fieldError('newPassword', l.authNewPasswordField),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          PasswordRulesList(password: _password.text),
          const SizedBox(height: 16),
          PasswordField(
            key: const Key('security-confirm'),
            controller: _confirm,
            label: l.authConfirmPasswordLabel,
            autofillHints: const [AutofillHints.newPassword],
            errorText: fieldError(
              'confirmPassword',
              l.authConfirmPasswordField,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('security-submit'),
            onPressed: state.pending ? null : _submit,
            child: state.pending
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.profilePasswordSave),
          ),
        ],
      ),
    );
  }
}
