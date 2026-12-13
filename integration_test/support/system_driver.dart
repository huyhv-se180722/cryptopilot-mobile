// Shared driver of the system tests (T-174): starts the app as `lib/main.dart`
// composes it, signs in through the screens, waits on a slow emulator without
// pumpAndSettle (spinners and live prices never settle), runs server calls
// while the frames keep coming, and prints every check as
// `CHECK:OK|FAIL <name> — <detail>` for `tool/run_system_tests.ps1`.
//
// The tests run against a real backend (not part of `flutter test`):
//
//   flutter test integration_test/<file>_test.dart -d emulator-5554 \
//     --dart-define=LOGIN_EMAIL=... --dart-define=LOGIN_PASSWORD=...

import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/web/web_links.dart';
import 'package:cryptopilot_mobile/core/widgets/account_button.dart';
import 'package:cryptopilot_mobile/features/account/application/own_avatar.dart';
import 'package:cryptopilot_mobile/features/ai/presentation/ai_conversations_screen.dart';
import 'package:cryptopilot_mobile/features/alerts/application/alerts_controller.dart';
import 'package:cryptopilot_mobile/features/alerts/presentation/alert_sheet.dart';
import 'package:cryptopilot_mobile/features/market/presentation/pair_actions.dart';
import 'package:cryptopilot_mobile/features/notifications/application/notifications_controller.dart';
import 'package:cryptopilot_mobile/features/notifications/domain/notification.dart';
import 'package:cryptopilot_mobile/features/paper/presentation/trade_entry.dart';
import 'package:cryptopilot_mobile/features/watchlist/presentation/watchlist_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const loginEmail = String.fromEnvironment('LOGIN_EMAIL');
const loginPassword = String.fromEnvironment('LOGIN_PASSWORD');

/// The browser is the one thing faked: the links it would open are kept.
class RecordingBrowser implements WebLinks {
  final List<String> opened = [];

  @override
  Future<bool> open(String path) async {
    opened.add(path);
    return true;
  }

  @override
  Future<bool> openAddress(String address) async {
    opened.add(address);
    return true;
  }
}

/// A name no earlier run used, so a run never meets the data of another.
String runTag() {
  final now = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '[ST] ${two(now.month)}${two(now.day)}-'
      '${two(now.hour)}${two(now.minute)}${two(now.second)}';
}

class SystemDriver {
  SystemDriver(this.tester);

  final WidgetTester tester;
  final RecordingBrowser browser = RecordingBrowser();
  final List<String> _failures = [];

  /// The copy of the tests is the English one (the language is chosen at
  /// launch); [vi] is for the language check.
  final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations vi = lookupAppLocalizations(const Locale('vi'));

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(CryptoPilotApp)));

  /// Starts signed out, in English, with the same composition root as
  /// `lib/main.dart` (keep the two in step).
  Future<void> launch() async {
    expect(loginEmail, isNotEmpty, reason: 'pass --dart-define=LOGIN_EMAIL');
    await SecureTokenStore().clear();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          savedLocaleProvider.overrideWithValue('en'),
          webLinksProvider.overrideWithValue(browser),
          pairActionsProvider.overrideWithValue(
            (_, pair) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WatchToggle(pair: pair),
                const SizedBox(width: 4),
                CreateAlertButton(pair: pair),
                const SizedBox(width: 4),
                TradeDemoButton(pair: pair),
              ],
            ),
          ),
          askAiOnPairProvider.overrideWithValue(askAiOnPair),
          openTradeOnPairProvider.overrideWithValue(openTradeOn),
          ownAvatarUrlProvider.overrideWith(
            (ref) => ref.watch(ownAvatarProvider).value,
          ),
          watchRowActionsProvider.overrideWithValue(
            (l) => [
              WatchRowAction(
                id: 'create-alert',
                label: l.alertCreate,
                run: (context, pair) => openAlertSheetFor(context, pair),
              ),
            ],
          ),
          notificationHooksProvider.overrideWithValue([
            (ref, arrived) {
              if (arrived.type == NotificationType.alert) {
                ref.read(alertsControllerProvider.notifier).triggered();
              }
            },
          ]),
        ],
        child: const CryptoPilotApp(),
      ),
    );
  }

  /// Signs in through SCR-05 and waits for the tab bar.
  Future<void> signIn() async {
    await mustSee(find.byKey(const Key('login-submit')), 'sign-in screen');
    await typeInto('login-email', loginEmail);
    await typeInto('login-password', loginPassword);
    await tapKey('login-submit');
    await mustSee(find.byType(NavigationBar), 'tab bar after sign-in');
    await settle(2000);
  }

  Future<void> launchSignedIn() async {
    await launch();
    await signIn();
  }

  /// Opens [location] through the router, as a deep link does.
  Future<void> go(String location) async {
    container.read(appRouterProvider).go(location);
    await settle(1200);
  }

  Future<void> push(String location) async {
    unawaited(container.read(appRouterProvider).push<void>(location));
    await settle(1200);
  }

  /// The path of the page on top, e.g. `/plan/<id>` after a save. The state's,
  /// not the configuration's: that one leaves out pushed pages.
  String get location => container.read(appRouterProvider).state.uri.path;

  /// Waits until the router shows a path under [prefix] and returns its last
  /// segment (the id of what was just saved).
  Future<String?> idAfter(String prefix) async {
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final path = location;
      if (path.startsWith(prefix) && path.length > prefix.length) {
        final id = path.substring(prefix.length).split('/').first;
        if (id != 'new') return Uri.decodeComponent(id);
      }
    }
    return null;
  }

  /// Picks today and the current time in the date and time pickers that the
  /// field at [key] opens.
  Future<void> pickNow(String key) async {
    await tapKey(key);
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(Navigator).first),
    ).okButtonLabel;
    await tapText(ok);
    await tapText(ok);
  }

  Future<bool> waitFor(Finder finder, {int seconds = 30}) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isNotEmpty) return true;
    }
    return false;
  }

  Future<bool> waitGone(Finder finder, {int seconds = 20}) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isEmpty) return true;
    }
    return false;
  }

  /// Fails the test at once: the steps after it cannot run.
  Future<void> mustSee(Finder finder, String what, {int seconds = 30}) async {
    final shown = await waitFor(finder, seconds: seconds);
    check(what, shown, shown ? 'shown' : '$finder never showed');
    if (!shown) finish();
  }

  Future<void> settle([int ms = 1500]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Runs [work] while the frames keep coming, so the app's own requests and
  /// pushes go on meanwhile.
  Future<T> io<T>(Future<T> work, {int seconds = 30}) async {
    var done = false;
    T? value;
    Object? error;
    Future<void> watch() async {
      try {
        value = await work;
      } on Object catch (e) {
        error = e;
      }
      done = true;
    }

    unawaited(watch());
    for (var i = 0; i < seconds * 10 && !done; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (error != null) throw error!;
    if (!done) throw TimeoutException('server call');
    return value as T;
  }

  /// Polls the server until [test] holds on what [read] returns.
  Future<bool> serverShows<T>(
    Future<T> Function() read,
    bool Function(T value) test, {
    int tries = 10,
  }) async {
    for (var i = 0; i < tries; i++) {
      if (test(await io(read()))) return true;
      await settle(1000);
    }
    return false;
  }

  /// Scrolls [finder] into view only when it cannot be hit where it is:
  /// scrolling a tab's page (e.g. Markets) would take its button away.
  Future<void> _reveal(Finder finder) async {
    if (finder.hitTestable().evaluate().isNotEmpty) return;
    await tester.ensureVisible(finder.first);
    await settle(300);
  }

  Future<void> tap(Finder finder, String what) async {
    await mustSee(finder, what);
    await settle(500);
    await _reveal(finder);
    final target = finder.hitTestable().evaluate().isNotEmpty
        ? finder.hitTestable()
        : finder;
    if (target.evaluate().isEmpty) {
      check('$what still there to tap', false, 'it went away');
      finish();
    }
    await tester.tap(target.first, warnIfMissed: false);
    await settle(800);
  }

  Future<void> tapKey(String key) => tap(find.byKey(Key(key)), key);

  Future<void> tapText(String text) => tap(find.text(text), '"$text"');

  /// Types into the text field at [key] (the field itself or one inside it).
  Future<void> typeInto(String key, String text) async {
    final keyed = find.byKey(Key(key));
    await mustSee(keyed, key);
    final inner = find.descendant(
      of: keyed,
      matching: find.byType(EditableText),
    );
    final field = inner.evaluate().isNotEmpty ? inner : keyed;
    await _reveal(field);
    await tester.enterText(field.first, text);
    await settle(500);
  }

  /// Scrolls the first scrollable until [finder] is built.
  Future<void> scrollTo(Finder finder, {Finder? within}) async {
    if (finder.evaluate().isNotEmpty) {
      await _reveal(finder);
      return;
    }
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: within ?? verticalList,
      maxScrolls: 40,
    );
    await settle(500);
  }

  /// The innermost vertical list on screen (the page's own, not a tab bar).
  Finder get verticalList => find
      .byWidgetPredicate(
        (w) =>
            w is Scrollable &&
            (w.axisDirection == AxisDirection.down ||
                w.axisDirection == AxisDirection.up),
      )
      .hitTestable()
      .last;

  /// Scrolls the list at key [list] until [finder] is built and can be hit:
  /// a long form builds its lower fields only when they come near. Returns
  /// whether it was found.
  Future<bool> findIn(String list, Finder finder) async {
    await mustSee(find.byKey(Key(list)), list);
    if (await waitFor(finder, seconds: 2)) {
      await _reveal(finder);
      return true;
    }
    final scrollable = find
        .descendant(
          of: find.byKey(Key(list)),
          matching: find.byType(Scrollable),
        )
        .first;
    // From the top, so a field above the current position is met too.
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await settle(300);
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      final position = tester.state<ScrollableState>(scrollable).position;
      if (position.pixels >= position.maxScrollExtent) break;
      position.jumpTo(
        (position.pixels + 200).clamp(0, position.maxScrollExtent),
      );
      await settle(200);
    }
    if (finder.evaluate().isEmpty) return false;
    await _reveal(finder);
    return true;
  }

  /// [findIn] for the widget at [key]; the next step reports a missing one.
  Future<void> scrollIn(String list, String key) =>
      findIn(list, find.byKey(Key(key)));

  /// Waits for [finder], scrolling the page's list down to it if needed.
  Future<void> mustFind(Finder finder, String what) async {
    if (!await waitFor(finder, seconds: 5)) {
      try {
        await scrollTo(finder);
      } on Object {
        // Not in the list either: reported below.
      }
    }
    await mustSee(finder, what, seconds: 10);
  }

  /// The system Back: closes a sheet or dialog, or leaves the page.
  Future<void> back() async {
    await tester.binding.handlePopRoute();
    await settle(1000);
  }

  void check(String name, bool ok, [String detail = '']) {
    // ignore: avoid_print
    print(
      'CHECK:${ok ? 'OK' : 'FAIL'} $name${detail.isEmpty ? '' : ' — $detail'}',
    );
    if (!ok) _failures.add('$name — $detail');
    final error = tester.takeException();
    if (error != null) {
      // ignore: avoid_print
      print('CHECK:FAIL render error after $name — $error');
      _failures.add('render error after $name — $error');
    }
  }

  /// Ends the test: every failed check is listed.
  void finish() => expect(_failures, isEmpty, reason: _failures.join('\n'));
}
