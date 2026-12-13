// System test (T-174): a trading plan saved as a draft and cancelled (SCR-17,
// SCR-18), a manual trade recorded, edited and deleted in the journal
// (SCR-22) and the performance page (SCR-23), against a running backend.
// Every step is read back from the server; the test removes what it adds.
//
//   flutter test integration_test/plan_journal_test.dart -d emulator-5554 \
//     --dart-define=LOGIN_EMAIL=... --dart-define=LOGIN_PASSWORD=...

import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/market/data/market_api.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/system_driver.dart';

const symbol = 'BTCUSDT';

/// BTCUSDT prices have two decimals (tick 0.01).
String priceAt(Decimal last, String factor) =>
    (last * Decimal.parse(factor)).round(scale: 2).toStringAsFixed(2);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plan draft, manual journal trade and performance', (
    tester,
  ) async {
    final t = SystemDriver(tester);
    final l = t.l;
    await t.launchSignedIn();
    final plans = t.container.read(planDetailApiProvider);
    final journal = t.container.read(journalApiProvider);
    final market = t.container.read(marketApiProvider);
    final tag = runTag();

    final stats = await t.io(market.stats(Market.spot, symbol));
    final last = Decimal.parse(stats.lastPrice ?? stats.markPrice ?? '0');
    t.check('last price of $symbol', last > Decimal.zero, '$last');
    if (last <= Decimal.zero) t.finish();

    // SCR-17: a Spot long limit plan, saved as a draft.
    final entry = priceAt(last, '0.99');
    final stop = priceAt(last, '0.97');
    final target = priceAt(last, '1.05');
    // Opened from a tab, as a Trader does, so Back has a page to return to.
    await t.go('/home');
    await t.push('/plan/new');
    await t.tapKey('plan-form-pair');
    await t.typeInto('plan-form-pair-search', 'BTC');
    await t.tapKey('plan-form-pair-$symbol');
    for (final (field, text) in [
      ('plan-form-entry', entry),
      ('plan-form-stop-loss', stop),
      ('plan-form-take-profit', target),
      ('plan-form-note', '$tag plan'),
    ]) {
      await t.scrollIn('plan-form', field);
      await t.typeInto(field, text);
    }
    await t.settle(2500);
    await t.tapKey('plan-form-save-draft');
    final planId = await t.idAfter('/plan/');
    t.check('plan saved and opened', planId != null, t.location);
    if (planId == null) t.finish();

    final saved = await t.io(plans.plan(planId!));
    t.check(
      'server has the draft as entered',
      saved.status == PlanStatus.draft &&
          saved.note == '$tag plan' &&
          Decimal.parse(saved.entryPrice ?? '0') == Decimal.parse(entry) &&
          Decimal.parse(saved.stopLoss ?? '0') == Decimal.parse(stop) &&
          Decimal.parse(saved.takeProfit ?? '0') == Decimal.parse(target),
      '${saved.status.wire} ${saved.entryPrice} ${saved.stopLoss} '
          '${saved.takeProfit}',
    );

    // SCR-18: cancel the draft.
    await t.mustSee(find.byKey(const Key('plan-detail')), 'plan detail');
    await t.tapKey('plan-cancel');
    await t.tapKey('plan-cancel-confirm');
    t.check(
      'server shows the plan cancelled',
      await t.serverShows(
        () => plans.plan(planId),
        (p) => p.status == PlanStatus.cancelled,
      ),
    );

    // SCR-22: a manual Spot trade, still open.
    await t.go('/home');
    await t.push('/journal/new');
    await t.mustSee(find.byKey(const Key('manual-form')), 'manual trade form');
    // The pairs of the dropdown come from the server.
    await t.settle(2000);
    await t.tapKey('manual-pair-${Market.spot.wire}');
    await t.tap(find.text(symbol).last, 'pair $symbol in the list');
    await t.scrollIn('manual-form', 'manual-entry-price');
    await t.typeInto('manual-entry-price', entry);
    await t.scrollIn('manual-form', 'manual-quantity');
    await t.typeInto('manual-quantity', '0.001');
    await t.scrollIn('manual-form', 'manual-entry-time');
    await t.pickNow('manual-entry-time');
    await t.scrollIn('manual-form', 'manual-setup');
    await t.typeInto('manual-setup', '$tag setup');
    await t.tapKey('manual-save');
    final entryId = await t.idAfter('/journal/');
    t.check('trade recorded and opened', entryId != null, t.location);
    if (entryId == null) t.finish();

    final recorded = await t.io(journal.entry(entryId!));
    t.check(
      'server has the trade as entered',
      recorded.entry.market == Market.spot &&
          Decimal.parse(recorded.entry.entryPrice) == Decimal.parse(entry) &&
          Decimal.parse(recorded.entry.quantity) == Decimal.parse('0.001') &&
          recorded.setupDescription == '$tag setup',
      '${recorded.entry.entryPrice} ${recorded.entry.quantity}',
    );

    // Edit the quantity.
    await t.mustSee(find.byKey(const Key('journal-entry')), 'journal entry');
    await t.tapKey('journal-menu');
    await t.tapKey('journal-edit');
    await t.scrollIn('manual-form', 'manual-quantity');
    await t.typeInto('manual-quantity', '0.002');
    await t.tapKey('manual-save');
    t.check(
      'server keeps the edited quantity',
      await t.serverShows(
        () => journal.entry(entryId),
        (d) => Decimal.parse(d.entry.quantity) == Decimal.parse('0.002'),
      ),
    );

    // Delete it.
    await t.mustSee(find.byKey(const Key('journal-entry')), 'journal entry');
    await t.tapKey('journal-menu');
    await t.tapKey('journal-delete');
    await t.tapKey('journal-delete-confirm');
    await t.settle(2000);
    Object? gone;
    try {
      await t.io(journal.entry(entryId));
    } on ApiFailure catch (failure) {
      gone = failure;
    }
    t.check(
      'server no longer has the trade (404)',
      gone is ProblemFailure && gone.problem.status == 404,
      '$gone',
    );

    // SCR-23: the performance page shows figures or its empty state, never
    // its failure.
    await t.go('/performance');
    const outcomes = {
      'performance-cards',
      'performance-empty',
      'performance-failure',
    };
    await t.mustSee(find.byKey(const Key('performance')), 'performance page');
    await t.waitGone(find.byKey(const Key('performance-loading')));
    final shown = await t.findIn(
      'performance',
      find.byWidgetPredicate((w) {
        final key = w.key;
        return key is ValueKey<String> && outcomes.contains(key.value);
      }),
    );
    t.check(
      'performance page loads',
      shown &&
          find.byKey(const Key('performance-failure')).evaluate().isEmpty &&
          find.text(l.commonRetry).evaluate().isEmpty,
    );

    t.finish();
  });
}
