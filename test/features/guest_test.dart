import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/academy_fakes.dart';
import '../support/community_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-161: a guest reads Markets, the community and the Academy (the web's
/// `ReaderRoute`) and is asked to sign in only for an action.
void main() {
  late FakeCommunityApi community;
  late FakeAcademyApi academy;
  late FakeTransport transport;

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  GoRouter routerOf(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(CryptoPilotApp)),
  ).read(appRouterProvider);

  String location(WidgetTester tester) =>
      routerOf(tester).routerDelegate.currentConfiguration.last.matchedLocation;

  /// SCR-04 without a session, then "Browse without an account".
  Future<void> browse(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
  }) async {
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          settings: MemorySettingsStore(),
          clock: () => communityNow,
          community: community,
          academy: academy,
        ),
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    if (brightness == Brightness.dark) {
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CryptoPilotApp)),
      );
      unawaited(
        container.read(themeModeProvider.notifier).select(ThemeMode.dark),
      );
      await frames(tester);
    }
    await tester.ensureVisible(find.byKey(const Key('open-guest')));
    await tester.tap(find.byKey(const Key('open-guest')));
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  setUp(() {
    community = FakeCommunityApi();
    academy = FakeAcademyApi();
  });

  testWidgets('SCR-04 opens the guest pages: Markets without the '
      'Watchlist, alerts or account; a pair asks to sign in', (tester) async {
    await browse(tester);

    expect(find.byKey(const Key('guest-banner')), findsOneWidget);
    expect(find.text('Browsing as a guest'), findsOneWidget);
    expect(find.text('Watchlist'), findsNothing);
    expect(find.byKey(const Key('open-alerts')), findsNothing);
    expect(find.byKey(const Key('open-account')), findsNothing);
    expect(find.text('Spot'), findsOneWidget);
    // The public market topics, without a token.
    expect(transport.last.headers, isNot(contains('Authorization')));

    await tester.tap(find.byKey(const Key('row-spot-BTCUSDT')));
    await frames(tester);
    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(location(tester), Routes.guest);

    await tester.tap(find.byKey(const Key('sign-in-prompt-sign-in')));
    await frames(tester);
    expect(location(tester), Routes.login);
    await unmount(tester);
  });

  testWidgets('the community reads; Saved, My posts and Following are '
      'hidden, and a like asks to sign in', (tester) async {
    await browse(tester);
    await tester.tap(find.text('Community').last);
    await frames(tester);

    expect(find.text('BTC holds 76k'), findsOneWidget);
    expect(find.byKey(const Key('community-tab-latest')), findsOneWidget);
    expect(find.byKey(const Key('community-tab-saved')), findsNothing);
    expect(find.byKey(const Key('community-tab-mine')), findsNothing);
    expect(find.byKey(const Key('community-tab-following')), findsNothing);

    await tester.tap(find.byTooltip('Like').first);
    await frames(tester);
    expect(find.text('Sign in to join the discussion'), findsOneWidget);
    expect(community.calls.where((c) => c.startsWith('like')), isEmpty);
    await unmount(tester);
  });

  testWidgets('a post reads with its comments; the comment box asks to '
      'sign in', (tester) async {
    await browse(tester);
    await tester.tap(find.text('Community').last);
    await frames(tester);
    await tester.tap(find.text('BTC holds 76k'));
    await frames(tester);

    expect(location(tester), '/community/p1');
    expect(find.text('Agree'), findsWidgets);
    expect(find.byKey(const Key('post-guest-sign-in')), findsOneWidget);
    await tester.tap(find.byKey(const Key('post-guest-sign-in')));
    await frames(tester);
    expect(find.text('Create free account'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the Academy reads without the progress; a lesson asks to '
      'sign in to track it', (tester) async {
    await browse(tester);
    await tester.tap(find.text('Academy').last);
    await frames(tester);

    expect(academy.calls, contains('lessons page=1'));
    expect(academy.calls.where((c) => c.contains('progress')), isEmpty);

    unawaited(routerOf(tester).push('/academy/lesson/lesson-1'));
    await frames(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('lesson-mark')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Sign in to track your progress'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lesson-mark')));
    await frames(tester);
    expect(find.byKey(const Key('sign-in-prompt')), findsOneWidget);
    expect(academy.calls.where((c) => c.startsWith('mark')), isEmpty);
    await unmount(tester);
  });

  testWidgets('a Trader page opened by a guest goes to SCR-04', (tester) async {
    await browse(tester);
    unawaited(routerOf(tester).push(Routes.news));
    await frames(tester);
    expect(location(tester), Routes.login);
    await unmount(tester);
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: SCR-04 and the three guest '
        'tabs fit', (tester) async {
      tester.view
        ..physicalSize = const Size(360 * 3, 760 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await browse(tester, brightness: brightness);
      expect(tester.takeException(), isNull);
      for (final tab in ['Community', 'Academy', 'Markets']) {
        await tester.tap(find.text(tab).last);
        await frames(tester);
        expect(tester.takeException(), isNull, reason: tab);
      }
      await unmount(tester);
    });
  }
}
