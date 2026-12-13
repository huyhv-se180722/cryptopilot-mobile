// System test (T-174): the community profile edited and restored (account),
// the subscription plans and a checkout quote (SCR-30, SCR-31; no order is
// created, so no payment gateway is called), the payment history (SCR-32) and
// one AI question (SCR-29), against a running backend.
//
//   flutter test integration_test/account_billing_ai_test.dart -d emulator-5554 \
//     --dart-define=LOGIN_EMAIL=... --dart-define=LOGIN_PASSWORD=...

import 'package:cryptopilot_mobile/features/account/data/profile_api.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/subscription/data/billing_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/system_driver.dart';

Finder keyStarting(String prefix) => find.byWidgetPredicate((w) {
  final key = w.key;
  return key is ValueKey<String> && key.value.startsWith(prefix);
});

String? keyOf(Finder finder) {
  final key = finder.evaluate().first.widget.key;
  return key is ValueKey<String> ? key.value : null;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('profile, subscription quote, payment history and AI', (
    tester,
  ) async {
    final t = SystemDriver(tester);
    final l = t.l;
    await t.launchSignedIn();
    final profiles = t.container.read(profileApiProvider);
    final billing = t.container.read(billingApiProvider);
    final ai = t.container.read(aiApiProvider);
    final tag = runTag();

    // Account › edit profile: a new bio is kept by the server, then the old
    // one is put back.
    final oldBio = (await t.io(profiles.profile())).bio ?? '';
    Future<void> saveBio(String bio) async {
      await t.go('/home');
      await t.push('/profile/community');
      await t.typeInto('edit-profile-bio', bio);
      await t.tapKey('edit-profile-save');
      t.check(
        'MSG14 after saving the bio',
        await t.waitFor(find.text(l.msg14), seconds: 15),
      );
    }

    final newBio = '$tag bio';
    await saveBio(newBio);
    t.check(
      'server keeps the new bio',
      await t.serverShows(profiles.profile, (p) => p.bio == newBio),
    );
    await saveBio(oldBio);
    t.check(
      'old bio restored',
      await t.serverShows(profiles.profile, (p) => (p.bio ?? '') == oldBio),
    );

    // SCR-30 / SCR-31: the plans and a quote; the sheet is closed before Pay.
    final ordersBefore = (await t.io(billing.orders())).total;
    await t.go('/home');
    await t.push('/subscription');
    await t.mustSee(keyStarting('billing-package-'), 'plans listed');
    final packages = await t.io(billing.packages());
    // The page shows the monthly plans, then the yearly ones on their tab.
    final missing = {for (final p in packages) p.code};
    for (final period in [l.billingYearly, l.billingMonthly]) {
      await t.scrollIn('billing-plans', 'billing-period');
      await t.tapText(period);
      for (final code in missing.toList()) {
        final card = find.byKey(Key('billing-package-$code'));
        if (await t.findIn('billing-plans', card)) missing.remove(code);
      }
    }
    t.check(
      'every server package is shown',
      packages.isNotEmpty && missing.isEmpty,
      missing.isEmpty
          ? packages.map((p) => p.code).join(', ')
          : 'missing ${missing.join(', ')}',
    );
    final buy = keyStarting('billing-buy-');
    if (await t.findIn('billing-plans', buy)) {
      final buyKey = keyOf(buy)!;
      await t.tapKey(buyKey);
      t.check(
        'checkout quote shown',
        await t.waitFor(find.byKey(const Key('billing-quote-amount'))),
        buyKey,
      );
      t.check(
        'a gateway to choose, or the no-gateway notice',
        await t.waitFor(keyStarting('billing-gateway-'), seconds: 5) ||
            find.byKey(const Key('billing-no-gateway')).evaluate().isNotEmpty,
      );
      t.check(
        'no checkout error',
        find.byKey(const Key('billing-checkout-error')).evaluate().isEmpty,
      );
      // Close the sheet without paying.
      await tester.tapAt(const Offset(20, 40));
      await t.settle(1000);
    } else {
      t.check('no plan to buy for this account', true, 'skipped the quote');
    }
    t.check(
      'no order created by the quote',
      (await t.io(billing.orders())).total == ordersBefore,
    );

    // SCR-32: the payment history loads.
    await t.go('/home');
    await t.push('/subscription/payments');
    const historyOutcomes = {
      'billing-history-list',
      'billing-history-empty',
      'billing-history-failure',
    };
    await t.waitFor(
      find.byWidgetPredicate((w) {
        final key = w.key;
        return key is ValueKey<String> && historyOutcomes.contains(key.value);
      }),
    );
    t.check(
      'payment history loads',
      find.byKey(const Key('billing-history-failure')).evaluate().isEmpty &&
          (find
                  .byKey(const Key('billing-history-list'))
                  .evaluate()
                  .isNotEmpty ||
              find
                  .byKey(const Key('billing-history-empty'))
                  .evaluate()
                  .isNotEmpty),
    );

    // SCR-29: one question; an answer, or the server's quota notice when
    // today's questions are used up.
    final before = {
      for (final c in (await t.io(ai.conversations())).items) c.id,
    };
    final quota = await t.io(ai.quota());
    await t.go('/home');
    await t.push('/ai/new');
    if (!quota.canAsk) {
      t.check(
        'quota notice or upgrade card shown when no question can be asked',
        await t.waitFor(
          find.byKey(Key(quota.notIncluded ? 'ai-upgrade' : 'ai-notice')),
        ),
        'used ${quota.used} of ${quota.limit}',
      );
    } else {
      await t.typeInto('ai-input', 'What is a stop-loss? ($tag)');
      // A market question needs its coin: Send stays off until one is picked.
      bool canSend() =>
          tester
              .widget<IconButton>(find.byKey(const Key('ai-send')))
              .onPressed !=
          null;
      t.check(
        'Send is off and the hint asks for a coin',
        !canSend() && find.text(l.aiPairNeedsChoice).evaluate().isNotEmpty,
      );
      await t.tapKey('ai-context-pair');
      await t.typeInto('ai-pair-search', 'BTC');
      await t.tapKey('ai-pair-BTCUSDT-${Market.spot.wire}');
      t.check('Send is on once a coin is picked', canSend());
      await t.tapKey('ai-send');
      final answered = await t.waitFor(
        find.byWidgetPredicate((w) {
          final key = w.key;
          return key is ValueKey<String> &&
              (key.value.startsWith('ai-answer-') ||
                  key.value.startsWith('ai-failed-'));
        }),
        seconds: 120,
      );
      t.check(
        'AI answered',
        answered && keyStarting('ai-answer-').evaluate().isNotEmpty,
        keyStarting('ai-failed-').evaluate().isNotEmpty
            ? 'the question failed'
            : (answered ? 'answer shown' : 'no answer in 120 s'),
      );
      final after = await t.io(ai.conversations());
      final created = after.items.where((c) => !before.contains(c.id));
      t.check('server has the new conversation', created.length == 1);
      if (created.isNotEmpty) {
        final id = created.first.id;
        await t.tapKey('ai-chat-menu');
        await t.tapKey('ai-chat-delete');
        await t.tapKey('ai-delete-confirm');
        t.check(
          'server no longer lists the conversation',
          await t.serverShows(
            ai.conversations,
            (page) => page.items.every((c) => c.id != id),
          ),
        );
      }
    }

    t.finish();
  });
}
