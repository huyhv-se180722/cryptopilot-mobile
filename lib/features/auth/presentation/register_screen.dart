import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../application/register_controller.dart';
import '../application/reset_password_controller.dart' show passwordsDifferCode;
import 'auth_scaffold.dart';
import 'password_field.dart';

/// SCR-02 Register (UC-01, SRS 3.2.1). Registering never signs in: success
/// shows MSG05 and the check-your-mailbox step, whose link opens the web
/// (D-166); the Trader then signs in here. The form's state and the calls
/// are [RegisterController]'s.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _accepted = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final created = await ref
        .read(registerControllerProvider.notifier)
        .submit(
          displayName: _name.text,
          email: _email.text,
          password: _password.text,
          confirm: _confirm.text,
          acceptsDisclaimer: _accepted,
        );
    if (!created) return;
    // SRS 5.3: MSG05 is a toast; the step below keeps what to do next.
    messenger.showSnackBar(
      SnackBar(content: Text(l.msg05(_email.text.trim()))),
    );
  }

  void _toSignIn() => context.canPop() ? context.pop() : context.go('/login');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(registerControllerProvider);
    if (state.registeredEmail case final email?) {
      return _CheckMailbox(email: email, onSignIn: _toSignIn);
    }

    String? fieldError(String field, String label) =>
        switch (state.fieldErrors[field]) {
          null => null,
          passwordsDifferCode => l.authPasswordsDiffer,
          final code => messageText(l, code, field: label),
        };
    final consentError = fieldError('acceptsDisclaimer', l.authDisclaimerField);

    return AuthScaffold(
      showBack: true,
      title: l.authRegisterTitle,
      subtitle: l.authRegisterSubtitle,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.failure case final failure?)
              FormBanner(message: failureText(l, failure)),
            TextField(
              key: const Key('register-name'),
              controller: _name,
              maxLength: 50,
              autofillHints: const [AutofillHints.nickname],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l.authDisplayNameLabel,
                counterText: '',
                errorText: fieldError('displayName', l.authDisplayNameField),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('register-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l.authEmailLabel,
                errorText: fieldError('email', l.authEmailField),
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              key: const Key('register-password'),
              controller: _password,
              label: l.authPasswordLabel,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              errorText: fieldError('password', l.authPasswordField),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            PasswordRulesList(password: _password.text),
            const SizedBox(height: 16),
            PasswordField(
              key: const Key('register-confirm'),
              controller: _confirm,
              label: l.authConfirmPasswordLabel,
              autofillHints: const [AutofillHints.newPassword],
              errorText: fieldError(
                'confirmPassword',
                l.authConfirmPasswordField,
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('register-consent'),
              value: _accepted,
              onChanged: state.pending
                  ? null
                  : (value) => setState(() => _accepted = value ?? false),
              title: Text(
                l.authDisclaimerConsent,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              subtitle: consentError == null
                  ? null
                  : Text(
                      consentError,
                      style: TextStyle(color: context.cp.negative),
                    ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('register-submit'),
              onPressed: state.pending ? null : _submit,
              child: state.pending
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.authRegisterSubmit),
            ),
            const SizedBox(height: 16),
            Text(l.authHaveAccount, textAlign: TextAlign.center),
            TextButton(onPressed: _toSignIn, child: Text(l.authSignInLink)),
          ],
        ),
      ),
    );
  }
}

/// The check-your-mailbox step of SCR-02: the address, resend with its
/// cooldown (MSG46 over the limit), and the way back to sign in.
class _CheckMailbox extends ConsumerWidget {
  const _CheckMailbox({required this.email, required this.onSignIn});

  final String email;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(registerControllerProvider);
    return AuthScaffold(
      showBack: true,
      title: l.authCheckMailTitle,
      subtitle: l.authCheckMailBody(email),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.mark_email_unread_outlined,
            size: 48,
            color: context.cp.muted,
          ),
          const SizedBox(height: 16),
          Text(l.authCheckMailHint, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          if (state.resendSent)
            FormBanner(message: l.authResendSent, positive: true),
          if (state.resendFailure case final failure?)
            FormBanner(message: failureText(l, failure)),
          OutlinedButton(
            key: const Key('register-resend'),
            onPressed: state.resendPending || state.resendWait > 0
                ? null
                : ref.read(registerControllerProvider.notifier).resend,
            child: Text(
              state.resendWait > 0
                  ? l.authResendIn(state.resendWait)
                  : l.authResendVerification,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('register-to-sign-in'),
            onPressed: onSignIn,
            child: Text(l.authGoToSignIn),
          ),
        ],
      ),
    );
  }
}
