import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/session_controller.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/account/application/profile_controller.dart';
import 'package:cryptopilot_mobile/features/account/application/risk_questionnaire_controller.dart';
import 'package:cryptopilot_mobile/features/account/domain/profile.dart';
import 'package:cryptopilot_mobile/features/auth/application/change_password_controller.dart';
import 'package:cryptopilot_mobile/features/auth/application/reset_password_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';

/// SCR-07 Profile and security (T-156, UC-06, UC-07, BR-66, BR-67).
void main() {
  group('view models', () {
    late FakeProfileApi profile;
    late FakePasswordApi password;
    late ProviderContainer container;

    Future<void> start() async {
      container = ProviderContainer(
        overrides: baseOverrides(
          store: MemoryTokenStore(),
          tokens: FakeAuthTokenApi(),
          profile: profile,
          password: password,
        ),
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      await container
          .read(sessionControllerProvider.notifier)
          .signIn(sessionFor('s'));
      await settle();
    }

    void hold<T>(ProviderListenable<T> provider) {
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
    }

    setUp(() {
      profile = FakeProfileApi();
      password = FakePasswordApi();
    });

    group('ProfileController', () {
      ProfileState state() => container.read(profileControllerProvider);
      ProfileController controller() =>
          container.read(profileControllerProvider.notifier);

      Future<void> begin() async {
        await start();
        hold(profileControllerProvider);
        await settle();
      }

      test('reads the profile and the risk profile', () async {
        await begin();

        expect(state().profile?.displayName, 'Pro Trader');
        expect(state().risk?.maxFuturesLeverage, 5);
        expect(state().loadFailure, isNull);
      });

      test('a failed read is kept for the retry', () async {
        profile.riskLoadError = const NetworkFailure();
        await begin();

        expect(state().loadFailure, isA<NetworkFailure>());
        expect(state().risk, isNull);
      });

      test('the client checks: name 2–50, capital > 0 with 8 decimals, '
          'risk 0.1–10 with 3 decimals; no call', () async {
        await begin();

        for (final (name, capital, risk) in [
          ('A', '0', '0.05'),
          ('A', '-5', '11'),
          ('A', '1.123456789', '1.2345'),
          ('A', 'abc', '1e2'),
        ]) {
          expect(
            await controller().save(
              displayName: name,
              defaultCapital: capital,
              defaultRiskPercent: risk,
              tradingStyle: null,
            ),
            isFalse,
          );
          expect(state().fieldErrors, {
            'displayName': 'MSG01',
            'defaultCapital': 'MSG15',
            'defaultRiskPercent': 'MSG15',
          });
        }
        expect(profile.updates, isEmpty);
      });

      test('save sends every field, an empty default as null, and reads the '
          'profile again', () async {
        await begin();

        expect(
          await controller().save(
            displayName: ' Swing King ',
            defaultCapital: '2500.50',
            defaultRiskPercent: ' ',
            tradingStyle: TradingStyle.day,
          ),
          isTrue,
        );

        final sent = profile.updates.single;
        expect(sent.displayName, 'Swing King');
        expect(sent.defaultCapital, '2500.50');
        expect(sent.defaultRiskPercent, isNull);
        expect(sent.tradingStyle, TradingStyle.day);
        expect(state().profile?.displayName, 'Swing King');
        expect(state().profile?.defaultRiskPercent, isNull);
      });

      test('the bounds pass: 0.1 and 10 %, 20 + 8 digits', () async {
        await begin();

        for (final (capital, risk) in [
          ('0.00000001', '0.1'),
          ('99999999999999999999.99999999', '10'),
          ('', '2.125'),
        ]) {
          expect(
            await controller().save(
              displayName: 'Pro Trader',
              defaultCapital: capital,
              defaultRiskPercent: risk,
              tradingStyle: null,
            ),
            isTrue,
            reason: '$capital / $risk',
          );
        }
      });

      test('server field errors go under their fields', () async {
        profile.updateError = problem(
          400,
          'VALIDATION_FAILED',
          'MSG01',
          fields: {'defaultCapital': 'MSG15'},
        );
        await begin();

        await controller().save(
          displayName: 'Pro Trader',
          defaultCapital: '5',
          defaultRiskPercent: '',
          tradingStyle: null,
        );

        expect(state().fieldErrors, {'defaultCapital': 'MSG15'});
        expect(state().saveFailure, isNull);
      });

      test('choosing a profile saves it and reads the limits again', () async {
        await begin();

        expect(await controller().chooseRisk(RiskProfile.conservative), isTrue);

        expect(profile.chosen.single, (RiskProfile.conservative, false));
        expect(state().risk?.riskProfile, RiskProfile.conservative);
        expect(state().risk?.maxFuturesLeverage, 3);
      });

      test('AGGRESSIVE goes with the MSG48 confirmation; a refusal is '
          'kept', () async {
        await begin();

        await controller().chooseRisk(
          RiskProfile.aggressive,
          confirmAggressive: true,
        );
        expect(profile.chosen.single, (RiskProfile.aggressive, true));

        profile.chooseError = problem(
          400,
          'RISK_PROFILE_CONFIRMATION_REQUIRED',
          'MSG48',
        );
        expect(await controller().chooseRisk(RiskProfile.balanced), isFalse);
        expect(state().riskFailure, isA<ProblemFailure>());
        expect(state().risk?.riskProfile, RiskProfile.aggressive);
      });
    });

    group('RiskQuestionnaireController', () {
      RiskQuestionnaireState state() =>
          container.read(riskQuestionnaireControllerProvider);
      RiskQuestionnaireController controller() =>
          container.read(riskQuestionnaireControllerProvider.notifier);

      test('every question answered before the server scores them; '
          'retake clears', () async {
        await start();
        hold(riskQuestionnaireControllerProvider);
        await settle();

        expect(state().questions, hasLength(2));
        controller().answer('Q1', 'B');
        expect(state().complete, isFalse);
        await controller().submit();
        expect(profile.answered, isEmpty);

        controller().answer('Q4', 'B');
        await controller().submit();
        expect(profile.answered.single, {'Q1': 'B', 'Q4': 'B'});
        expect(state().suggestion?.suggestedProfile, RiskProfile.aggressive);
        expect(profile.chosen, isEmpty, reason: 'a suggestion saves nothing');

        controller().retake();
        expect(state().suggestion, isNull);
        expect(state().answers, isEmpty);
      });
    });

    group('ChangePasswordController', () {
      ChangePasswordState state() =>
          container.read(changePasswordControllerProvider);
      ChangePasswordController controller() =>
          container.read(changePasswordControllerProvider.notifier);

      Future<void> begin() async {
        await start();
        hold(changePasswordControllerProvider);
      }

      test(
        'empty, weak and different: the message under each, no call',
        () async {
          await begin();

          await controller().submit(current: '', password: '', confirm: '');
          expect(state().fieldErrors, {
            'currentPassword': 'MSG01',
            'newPassword': 'MSG01',
            'confirmPassword': 'MSG01',
          });
          await controller().submit(
            current: 'Old12345',
            password: 'weak',
            confirm: 'other',
          );
          expect(state().fieldErrors, {
            'newPassword': 'MSG03',
            'confirmPassword': passwordsDifferCode,
          });
          expect(password.changes, isEmpty);
        },
      );

      test('success keeps this session', () async {
        await begin();

        expect(
          await controller().submit(
            current: 'Old12345',
            password: 'New12345',
            confirm: 'New12345',
          ),
          isTrue,
        );

        expect(password.changes.single, ('Old12345', 'New12345', 'New12345'));
        expect(container.read(sessionControllerProvider), isA<SignedIn>());
      });

      test('a wrong current password shows MSG08 under it', () async {
        password.error = problem(400, 'CURRENT_PASSWORD_INCORRECT', 'MSG08');
        await begin();

        await controller().submit(
          current: 'Wrong123',
          password: 'New12345',
          confirm: 'New12345',
        );

        expect(state().fieldErrors, {'currentPassword': 'MSG08'});
        expect(container.read(sessionControllerProvider), isA<SignedIn>());
      });
    });
  });

  group('SCR-07 screen', () {
    Future<({FakeProfileApi profile, FakePasswordApi password})> pump(
      WidgetTester tester, {
      Brightness brightness = Brightness.light,
      Profile? stored,
    }) async {
      tester.view.physicalSize = const Size(360, 800) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final profile = FakeProfileApi();
      if (stored != null) profile.current = stored;
      final password = FakePasswordApi();
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            profile: profile,
            password: password,
            chart: FakeChartSurface(),
            settings: MemorySettingsStore()
              ..values['theme_mode'] = brightness == Brightness.dark
                  ? 'dark'
                  : 'light',
          ),
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await frames(tester);
      unawaited(
        ProviderScope.containerOf(
          tester.element(find.byType(CryptoPilotApp)),
        ).read(appRouterProvider).push(Routes.profile),
      );
      await frames(tester);
      return (profile: profile, password: password);
    }

    for (final brightness in Brightness.values) {
      testWidgets('360 dp, ${brightness.name}: the Profile tab shows the '
          'profile, its defaults and the BR-66 limits', (tester) async {
        await pump(tester, brightness: brightness);

        expect(find.text('Profile and security'), findsOneWidget);
        expect(find.text('Pro Trader'), findsWidgets);
        expect(find.text('trader@cryptopilot.invalid'), findsOneWidget);
        expect(find.text('1000'), findsWidgets);
        await tester.scrollUntilVisible(
          find.text('Max futures leverage'),
          200,
          scrollable: _tabList,
        );
        expect(find.text('5x'), findsOneWidget);
        expect(find.text('1.00 %'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Save is off until a field changes; MSG15 names the range', (
      tester,
    ) async {
      final fakes = await pump(tester);
      final save = find.byKey(const Key('profile-save'));
      await tester.ensureVisible(save);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await tester.enterText(find.byKey(const Key('profile-risk')), '12');
      await frames(tester);
      await tester.ensureVisible(save);
      await frames(tester);
      await tester.tap(save);
      await frames(tester);

      expect(
        find.text('Default risk per trade must be between 0.1 and 10.'),
        findsOneWidget,
      );
      expect(fakes.profile.updates, isEmpty);

      await tester.enterText(find.byKey(const Key('profile-risk')), '2');
      await frames(tester);
      await tester.ensureVisible(save);
      await frames(tester);
      await tester.tap(save);
      await frames(tester);

      expect(fakes.profile.updates.single.defaultRiskPercent, '2');
      expect(find.text('Saved successfully.'), findsOneWidget);
    });

    testWidgets('stored decimals show without their scale padding', (
      tester,
    ) async {
      // The backend keeps the capital at scale 8 and the risk at scale 3.
      await pump(
        tester,
        stored: const Profile(
          email: 'trader@cryptopilot.invalid',
          displayName: 'Pro Trader',
          notifyEmail: true,
          notifyPush: false,
          tradingStyle: TradingStyle.swing,
          riskProfile: RiskProfile.balanced,
          defaultCapital: '10000.00000000',
          defaultRiskPercent: '1.500',
        ),
      );

      TextField field(String key) =>
          tester.widget<TextField>(find.byKey(Key(key)));
      expect(field('profile-capital').controller!.text, '10000');
      expect(field('profile-risk').controller!.text, '1.5');

      // Unpadded is not a change: Save stays off.
      final save = find.byKey(const Key('profile-save'));
      await tester.ensureVisible(save);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
    });

    testWidgets('AGGRESSIVE asks MSG48 first; Cancel saves nothing', (
      tester,
    ) async {
      final fakes = await pump(tester);
      final aggressive = find.byKey(const Key('risk-AGGRESSIVE'));
      await tester.scrollUntilVisible(aggressive, 200, scrollable: _tabList);
      await frames(tester);
      await tester.tap(aggressive);
      await tester.pump();
      final save = find.byKey(const Key('risk-save'));
      await tester.ensureVisible(save);
      await frames(tester);
      await tester.tap(save);
      await frames(tester);

      expect(
        find.textContaining('The Aggressive profile allows higher risk'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await frames(tester);
      expect(fakes.profile.chosen, isEmpty);

      await tester.tap(save);
      await frames(tester);
      await tester.tap(find.byKey(const Key('risk-confirm-aggressive')));
      await frames(tester);
      expect(fakes.profile.chosen.single, (RiskProfile.aggressive, true));
      expect(find.text('Saved successfully.'), findsOneWidget);
    });

    testWidgets('the questionnaire only pre-selects the suggested profile', (
      tester,
    ) async {
      final fakes = await pump(tester);
      final open = find.byKey(const Key('risk-questionnaire'));
      await tester.scrollUntilVisible(open, 200, scrollable: _tabList);
      await frames(tester);
      await tester.tap(open);
      await frames(tester);

      expect(find.text('Risk questionnaire'), findsOneWidget);
      await tester.tap(find.byKey(const Key('risk-answer-Q1-A')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('risk-answer-Q4-B')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('risk-questionnaire-submit')));
      await frames(tester);

      expect(find.text('Capacity score 7 · Attitude score 5'), findsOneWidget);
      await tester.tap(find.byKey(const Key('risk-suggestion-use')));
      await frames(tester);

      expect(fakes.profile.chosen, isEmpty);
      final save = find.byKey(const Key('risk-save'));
      await tester.ensureVisible(save);
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    });

    testWidgets('Security: a wrong current password shows MSG08, success '
        'clears the form with MSG14', (tester) async {
      final fakes = await pump(tester);
      await tester.tap(find.text('Security'));
      await frames(tester);

      Finder field(String key) => find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(TextField),
      );
      Future<void> fill() async {
        await tester.enterText(field('security-current'), 'Old12345');
        await tester.enterText(field('security-new'), 'New12345');
        await tester.enterText(field('security-confirm'), 'New12345');
        await frames(tester);
        await tester.ensureVisible(find.byKey(const Key('security-submit')));
        await frames(tester);
        await tester.tap(find.byKey(const Key('security-submit')));
        await frames(tester);
      }

      fakes.password.error = problem(
        400,
        'CURRENT_PASSWORD_INCORRECT',
        'MSG08',
      );
      await fill();
      expect(
        find.text('Incorrect email or password. Please check again.'),
        findsOneWidget,
      );

      fakes.password.error = null;
      await fill();
      expect(fakes.password.changes, hasLength(2));
      expect(find.text('Saved successfully.'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('security-current')).controller?.text,
        isEmpty,
      );
    });

    testWidgets('the account screen opens SCR-07 in the app', (tester) async {
      final web = FakeWebLinks();
      tester.view.physicalSize = const Size(360, 800) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            web: web,
            chart: FakeChartSurface(),
          ),
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await frames(tester);
      unawaited(
        ProviderScope.containerOf(
          tester.element(find.byType(CryptoPilotApp)),
        ).read(appRouterProvider).push(Routes.account),
      );
      await frames(tester);

      await tester.tap(find.byKey(const Key('open-profile')));
      await frames(tester);

      expect(find.text('Trading defaults'), findsOneWidget);
      expect(web.opened, isEmpty);
    });
  });
}

/// Splash and buttons animate forever, so pumpAndSettle cannot be used.
Future<void> frames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The vertical list of the open SCR-07 tab, not the tab view's own
/// sideways pager (the first Scrollable): the avatar block of T-165 made
/// the tab tall enough that the lower fields need a real scroll.
final _tabList = find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;
