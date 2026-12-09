import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/auth/session_controller.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/widgets/sign_in_prompt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fakes.dart';

/// T-161: a guest reads, and is asked to sign in only for an action.
void main() {
  final acted = <String>[];

  Future<void> pump(WidgetTester tester, {required bool signedIn}) async {
    acted.clear();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                // The app reads the session at launch; this screen too.
                ref.watch(isGuestProvider);
                return TextButton(
                  key: const Key('act'),
                  onPressed: () {
                    if (ensureSignedIn(context, ref)) acted.add('like');
                  },
                  child: const Text('Like'),
                );
              },
            ),
          ),
        ),
        GoRoute(
          path: signInPath,
          builder: (_, _) =>
              Scaffold(appBar: AppBar(), body: const Text('SCR-04')),
        ),
        GoRoute(
          path: signUpPath,
          builder: (_, _) =>
              Scaffold(appBar: AppBar(), body: const Text('SCR-02')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(signedIn ? storedFor('saved') : null),
          tokens: FakeAuthTokenApi(),
        ),
        retry: (_, _) => null,
        child: MaterialApp.router(
          routerConfig: router,
          theme: appTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('the prompt paths are the router\'s', () {
    expect(signInPath, Routes.login);
    expect(signUpPath, Routes.register);
  });

  testWidgets('a signed-in user acts with no prompt', (tester) async {
    await pump(tester, signedIn: true);

    await tester.tap(find.byKey(const Key('act')));
    await tester.pumpAndSettle();

    expect(acted, ['like']);
    expect(find.byKey(const Key('sign-in-prompt')), findsNothing);
  });

  testWidgets('a guest is asked to sign in, and Sign in opens SCR-04', (
    tester,
  ) async {
    await pump(tester, signedIn: false);

    await tester.tap(find.byKey(const Key('act')));
    await tester.pumpAndSettle();

    expect(acted, isEmpty);
    expect(find.text('Sign in to continue'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sign-in-prompt-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('SCR-04'), findsOneWidget);
  });

  testWidgets('Create free account opens SCR-02 over SCR-04', (tester) async {
    await pump(tester, signedIn: false);

    await tester.tap(find.byKey(const Key('act')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign-in-prompt-register')));
    await tester.pumpAndSettle();

    expect(find.text('SCR-02'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('SCR-04'), findsOneWidget);
  });
}
