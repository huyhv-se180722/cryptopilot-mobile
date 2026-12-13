// System test (T-174): watchlist, price alert and notifications (SCR-09
// watchlist, SCR-13, SCR-14, SCR-15) against a running backend. Every step is
// read back from the server; the test removes what it added.
//
//   flutter test integration_test/watchlist_alerts_test.dart -d emulator-5554 \
//     --dart-define=LOGIN_EMAIL=... --dart-define=LOGIN_PASSWORD=...

import 'package:cryptopilot_mobile/features/alerts/data/alert_api.dart';
import 'package:cryptopilot_mobile/features/alerts/domain/alert.dart';
import 'package:cryptopilot_mobile/features/notifications/data/notification_api.dart';
import 'package:cryptopilot_mobile/features/watchlist/data/watchlist_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/system_driver.dart';

/// Pairs tried in turn; the first one not watched yet is used.
const candidates = [
  'XRPUSDT',
  'ADAUSDT',
  'DOGEUSDT',
  'LTCUSDT',
  'LINKUSDT',
  'DOTUSDT',
  'TRXUSDT',
  'AVAXUSDT',
  'SOLUSDT',
  'BNBUSDT',
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('watchlist, price alert and notifications', (tester) async {
    final t = SystemDriver(tester);
    final l = t.l;
    await t.launchSignedIn();
    final watchlist = t.container.read(watchlistApiProvider);
    final alerts = t.container.read(alertApiProvider);
    final notifications = t.container.read(notificationApiProvider);
    final tag = runTag();

    // Markets › Watchlist.
    await t.go('/markets');
    await t.tapText(l.marketWatchlist);
    final before = await t.io(watchlist.list());
    final limit = before.limit;
    t.check(
      'watchlist has room',
      limit == null || before.items.length < limit,
      '${before.items.length} of ${limit ?? '∞'}',
    );
    final watched = {for (final item in before.items) item.symbol};
    final symbol = candidates.firstWhere(
      (s) => !watched.contains(s),
      orElse: () => '',
    );
    t.check('a pair not watched yet', symbol.isNotEmpty, symbol);
    if (symbol.isEmpty) t.finish();

    // Add the pair through the add-pair sheet.
    await t.tapKey('add-pair');
    await t.typeInto('add-pair-search', symbol.replaceAll('USDT', ''));
    await t.tap(
      find.descendant(
        of: find.byKey(Key('add-$symbol')),
        matching: find.text(l.watchAdd),
      ),
      'Add on $symbol',
    );
    t.check(
      'server has the added pair',
      await t.serverShows(
        watchlist.list,
        (w) => w.items.any((i) => i.symbol == symbol),
      ),
      symbol,
    );
    await t.back();
    await t.mustFind(find.byKey(Key('watch-row-$symbol')), 'watchlist row');

    // Edit its note.
    final note = '$tag note';
    await t.mustFind(find.byKey(Key('watch-menu-$symbol')), 'row menu');
    await t.tapKey('watch-menu-$symbol');
    await t.tapText(l.watchEdit);
    await t.typeInto('watch-note', note);
    await t.tapKey('watch-save');
    t.check(
      'server keeps the note',
      await t.serverShows(
        watchlist.list,
        (w) => w.items.any((i) => i.symbol == symbol && i.note == note),
      ),
    );
    await t.mustFind(find.byKey(Key('watch-note-$symbol')), 'note on the row');

    // A price alert 5 % above the last price, from the row's menu.
    await t.mustFind(find.byKey(Key('watch-menu-$symbol')), 'row menu');
    await t.tapKey('watch-menu-$symbol');
    await t.tapText(l.alertCreate);
    await t.mustSee(find.byKey(const Key('alert-step-5')), 'price shortcuts');
    await t.tapKey('alert-step-5');
    await t.tapKey('alert-save');
    Alert? created;
    t.check(
      'server has the active alert',
      await t.serverShows(alerts.list, (page) {
        for (final a in page.items) {
          if (a.symbol == symbol && a.status == AlertStatus.active) {
            created = a;
            return true;
          }
        }
        return false;
      }),
      symbol,
    );
    if (created == null) t.finish();
    final alertId = created!.id;
    t.check(
      'alert is a price alert with a threshold',
      created!.rule.type == AlertType.price && created!.rule.threshold != null,
      '${created!.rule.type.wire} ${created!.rule.threshold}',
    );

    // SCR-13: the alert is listed; delete it there.
    await t.go('/alerts');
    await t.mustFind(find.byKey(Key('alert-row-$alertId')), 'alert listed');
    await t.tapKey('alert-menu-$alertId');
    await t.tapText(l.alertDelete);
    await t.tapKey('confirm-delete-alert');
    t.check(
      'server no longer has the alert',
      await t.serverShows(
        alerts.list,
        (page) => page.items.every((a) => a.id != alertId),
      ),
    );
    t.check(
      'alert gone from the list',
      await t.waitGone(find.byKey(Key('alert-row-$alertId'))),
    );

    // Remove the pair again (MSG26 is asked only while alerts remain).
    await t.go('/markets');
    await t.tapText(l.marketWatchlist);
    await t.mustFind(find.byKey(Key('watch-menu-$symbol')), 'row menu');
    await t.tapKey('watch-menu-$symbol');
    await t.tapText(l.watchRemove);
    if (await t.waitFor(find.byKey(const Key('confirm-remove')), seconds: 3)) {
      await t.tapKey('confirm-remove');
    }
    t.check(
      'server no longer watches the pair',
      await t.serverShows(
        watchlist.list,
        (w) => w.items.every((i) => i.symbol != symbol),
      ),
    );
    t.check(
      'row gone from the watchlist',
      await t.waitGone(find.byKey(Key('watch-row-$symbol'))),
    );

    // SCR-15: mark everything read.
    await t.go('/notifications');
    if (await t.waitFor(find.byKey(const Key('mark-all-read')), seconds: 8)) {
      await t.tapKey('mark-all-read');
    }
    t.check(
      'server counts no unread notification',
      await t.serverShows(notifications.unreadCount, (n) => n == 0),
    );
    t.check(
      'no unread dot left',
      find
          .byWidgetPredicate((w) {
            final key = w.key;
            return key is ValueKey<String> &&
                key.value.startsWith('unread-dot-');
          })
          .evaluate()
          .isEmpty,
    );

    t.finish();
  });
}
