import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/session_controller.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/auth/application/register_controller.dart';
import 'package:cryptopilot_mobile/features/auth/application/reset_password_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

/// SCR-02 Register (T-156, UC-01, SRS 3.2.1, 3.2.2).
void main() {
  group('RegisterController', () {
    late FakeAuthApi auth;
    late ProviderContainer container;

    RegisterState state() => container.read(registerControllerProvider);
    RegisterController controller() =>
        container.read(registerControllerProvider.notifier);

    Future<void> begin() async {
      container = ProviderContainer(
        overrides: baseOverrides(
          store: MemoryTokenStore(),
          tokens: FakeAuthTokenApi(),
          auth: auth,
        ),
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      container.read(sessionControllerProvider);
      final subscription = container.listen(
        registerControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await settle();
    }

    Future<bool> submit({
      String name = 'New Trader',
      String email = 'new@example.invalid',
      String password = 'Secret123',
      String? confirm,
      bool accepted = true,
    }) => controller().submit(
      displayName: name,
      email: email,
      password: password,
      confirm: confirm ?? password,
      acceptsDisclaimer: accepted,
    );

    setUp(() => auth = FakeAuthApi());

    test('an empty form: the message under each field, no call', () async {
      await begin();

      expect(
        await submit(name: ' ', email: '', password: '', accepted: false),
        isFalse,
      );

      expect(state().fieldErrors, {
        'displayName': 'MSG01',
        'email': 'MSG01',
        'password': 'MSG01',
        'confirmPassword': 'MSG01',
        'acceptsDisclaimer': 'MSG01',
      });
      expect(auth.registered, isEmpty);
    });

    test('the server rules are checked first: name length, MSG02, BR-02, '
        'mismatch', () async {
      await begin();

      await submit(
        name: 'A',
        email: 'not-an-email',
        password: 'weakpass',
        confirm: 'other',
      );

      expect(state().fieldErrors, {
        'displayName': 'MSG01',
        'email': 'MSG02',
        'password': 'MSG03',
        'confirmPassword': passwordsDifferCode,
      });
      expect(auth.registered, isEmpty);
    });

    test('success sends the trimmed form and asks to check the mailbox; '
        'nobody is signed in', () async {
      await begin();

      expect(
        await submit(name: '  New Trader ', email: ' new@example.invalid '),
        isTrue,
      );

      expect(auth.registered.single, (
        'new@example.invalid',
        'New Trader',
        'Secret123',
        'Secret123',
        true,
      ));
      expect(state().registeredEmail, 'new@example.invalid');
      expect(container.read(sessionControllerProvider), isA<SignedOut>());
    });

    test('a taken address shows MSG04 under the email', () async {
      auth.registerError = problem(409, 'EMAIL_ALREADY_REGISTERED', 'MSG04');
      await begin();

      expect(await submit(), isFalse);

      expect(state().fieldErrors, {'email': 'MSG04'});
      expect(state().registeredEmail, isNull);
    });

    test('server field errors go under their fields, the mismatch under '
        'the confirmation', () async {
      auth.registerError = problem(
        400,
        'VALIDATION_FAILED',
        'MSG01',
        fields: {'confirmPasswordMatching': 'MSG03', 'displayName': 'MSG01'},
      );
      await begin();

      await submit();

      expect(state().fieldErrors, {
        'confirmPassword': 'MSG03',
        'displayName': 'MSG01',
      });
      expect(state().failure, isNull);
    });

    test('a failure no field carries goes to the banner', () async {
      auth.registerError = const NetworkFailure();
      await begin();

      await submit();

      expect(state().failure, isA<NetworkFailure>());
    });

    test('resend: the link again, then held for the 60 s cooldown', () async {
      await begin();
      await submit();

      await controller().resend();
      expect(auth.emails, ['new@example.invalid']);
      expect(state().resendSent, isTrue);
      expect(state().resendWait, RegisterController.resendCooldown);

      await controller().resend();
      expect(auth.resendCalls, 1, reason: 'held during the cooldown');
    });

    test('resend over the limit shows MSG46', () async {
      auth.resendError = problem(
        429,
        'VERIFICATION_RESEND_LIMITED',
        'MSG46',
        args: ['3600'],
      );
      await begin();
      await submit();

      await controller().resend();

      final failure = state().resendFailure;
      expect(failure, isA<ProblemFailure>());
      expect((failure! as ProblemFailure).problem.messageCode, 'MSG46');
      expect(state().resendSent, isFalse);
    });
  });

  group('SCR-02 screen', () {
    Future<FakeAuthApi> pump(
      WidgetTester tester, {
      Brightness brightness = Brightness.light,
    }) async {
      tester.view.physicalSize = const Size(360, 800) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final auth = FakeAuthApi();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...baseOverrides(
              store: MemoryTokenStore(),
              tokens: FakeAuthTokenApi(),
              auth: auth,
              settings: MemorySettingsStore()
                ..values['theme_mode'] = brightness == Brightness.dark
                    ? 'dark'
                    : 'light',
            ),
          ],
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await frames(tester);
      unawaited(
        ProviderScope.containerOf(
          tester.element(find.byType(CryptoPilotApp)),
        ).read(appRouterProvider).push(Routes.register),
      );
      await frames(tester);
      return auth;
    }

    Future<void> fill(WidgetTester tester) async {
      Finder field(String key) => find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(TextField),
      );
      await tester.enterText(
        find.byKey(const Key('register-name')),
        'New Trader',
      );
      await tester.enterText(
        find.byKey(const Key('register-email')),
        'new@example.invalid',
      );
      await tester.enterText(field('register-password'), 'Secret123');
      await tester.enterText(field('register-confirm'), 'Secret123');
      await tester.ensureVisible(find.byKey(const Key('register-consent')));
      await tester.tap(find.byKey(const Key('register-consent')));
      await tester.pump();
    }

    for (final brightness in Brightness.values) {
      testWidgets('360 dp, ${brightness.name}: the form fits and an empty '
          'submit shows every message', (tester) async {
        final auth = await pump(tester, brightness: brightness);

        expect(find.text('Create your account'), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('register-submit')));
        await tester.tap(find.byKey(const Key('register-submit')));
        await frames(tester);

        expect(find.text('The display name field is required.'), findsWidgets);
        expect(find.text('The confirmation field is required.'), findsWidgets);
        expect(auth.registered, isEmpty);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('success: MSG05, the check-your-mailbox step, resend with '
        'its countdown', (tester) async {
      final auth = await pump(tester);
      await fill(tester);
      await tester.ensureVisible(find.byKey(const Key('register-submit')));
      await tester.tap(find.byKey(const Key('register-submit')));
      await frames(tester);

      expect(
        find.text(
          'Account created. Please check new@example.invalid to verify your '
          'account.',
        ),
        findsOneWidget,
      );
      expect(find.text('Check your mailbox'), findsOneWidget);
      expect(
        find.text(
          'The verification link was sent to new@example.invalid. It is '
          'valid for 24 hours.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('register-resend')));
      await frames(tester);
      expect(auth.resendCalls, 1);
      expect(find.text('Resend in 60s'), findsOneWidget);

      await tester.tap(find.byKey(const Key('register-to-sign-in')));
      await frames(tester);
      expect(
        find.text('Welcome back. Sign in to continue to your workspace.'),
        findsOneWidget,
      );
    });

    testWidgets('a taken address shows MSG04 under the email', (tester) async {
      final auth = await pump(tester);
      auth.registerError = problem(409, 'EMAIL_ALREADY_REGISTERED', 'MSG04');
      await fill(tester);
      await tester.ensureVisible(find.byKey(const Key('register-submit')));
      await tester.tap(find.byKey(const Key('register-submit')));
      await frames(tester);

      expect(find.text('This email is already registered.'), findsOneWidget);
      expect(find.text('Check your mailbox'), findsNothing);
    });
  });
}

/// Splash and buttons animate forever, so pumpAndSettle cannot be used.
Future<void> frames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
