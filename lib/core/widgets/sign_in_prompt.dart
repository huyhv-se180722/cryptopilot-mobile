import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/session_controller.dart';
import '../i18n/app_localizations.dart';
import '../theme/cp_colors.dart';

/// The sign-in and sign-up paths, as `Routes.login` and `Routes.register`
/// of the router (which imports the features, so not imported here).
const signInPath = '/login';
const signUpPath = '/register';

/// A guest's action (T-161): `true` when signed in; otherwise asks the
/// guest to sign in and answers `false`. Reading needs no account (the web's
/// `ReaderRoute`); acting does.
bool ensureSignedIn(
  BuildContext context,
  WidgetRef ref, {
  String? title,
  String? body,
}) {
  if (!ref.read(isGuestProvider)) return true;
  unawaited(SignInPrompt.show(context, title: title, body: body));
  return false;
}

/// The bottom sheet of [ensureSignedIn]: why, then Sign in or Create a free
/// account.
class SignInPrompt extends StatelessWidget {
  const SignInPrompt({this.title, this.body, super.key});

  final String? title;
  final String? body;

  static Future<void> show(
    BuildContext context, {
    String? title,
    String? body,
  }) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => SignInPrompt(title: title, body: body),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final router = GoRouter.of(context);
    void open(String path) {
      Navigator.of(context).pop();
      router.go(signInPath);
      if (path != signInPath) unawaited(router.push(path));
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          key: const Key('sign-in-prompt'),
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.lock_open_outlined, size: 32, color: context.cp.muted),
              const SizedBox(height: 12),
              Text(
                title ?? l.guestSignInTitle,
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                body ?? l.guestSignInBody,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: context.cp.muted),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('sign-in-prompt-sign-in'),
                onPressed: () => open(signInPath),
                child: Text(l.guestSignIn),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                key: const Key('sign-in-prompt-register'),
                onPressed: () => open(signUpPath),
                child: Text(l.guestCreateAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
