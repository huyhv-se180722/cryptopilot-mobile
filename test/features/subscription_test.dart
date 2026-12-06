// T-160: SCR-30 Plans, the confirmation, the gateway page in the app,
// SCR-31 Payment result and SCR-32 Payment history, against
// BillingController of backend `origin/develop` `0631362b`, with the
// gateway's WebView replaced by a stand-in that hands over each address.
import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/subscription/domain/billing.dart';
import 'package:cryptopilot_mobile/features/subscription/presentation/payment_result_screen.dart';
import 'package:cryptopilot_mobile/features/subscription/presentation/payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/billing_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// The gateway page: records what it was asked to load and lets a test
/// navigate it.
class FakePaymentPage {
  Checkout? loaded;
  PaymentNavigation Function(Uri)? decide;
  VoidCallback? fail;

  PaymentNavigation go(String address) => decide!(Uri.parse(address));

  PaymentPageBuilder get builder =>
      ({
        required checkout,
        required decide,
        required onProgress,
        required onFailed,
        required attempt,
      }) {
        loaded = checkout;
        this.decide = decide;
        fail = onFailed;
        return const SizedBox(key: Key('fake-payment-page'));
      };
}

void main() {
  late FakeBillingApi api;
  late FakeWebLinks web;
  late FakePaymentPage page;

  setUp(() {
    api = FakeBillingApi();
    web = FakeWebLinks();
    page = FakePaymentPage();
  });

  Future<void> frames(WidgetTester tester, [int count = 10]) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(CryptoPilotApp)));

  Future<void> open(
    WidgetTester tester,
    String location, {
    Brightness brightness = Brightness.light,
  }) async {
    final transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            web: web,
            billing: api,
          ),
          paymentPageProvider.overrideWithValue(page.builder),
        ],
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    final container = containerOf(tester);
    if (brightness == Brightness.dark) {
      unawaited(
        container.read(themeModeProvider.notifier).select(ThemeMode.dark),
      );
    }
    unawaited(container.read(appRouterProvider).push(location));
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  /// Scrolls SCR-30 until [finder] is built, then fully on screen.
  Future<void> reach(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('billing-plans')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(finder);
    await tester.pump();
  }

  Future<void> buy(WidgetTester tester, String code) async {
    await reach(tester, find.byKey(Key('billing-buy-$code')));
    await tester.tap(find.byKey(Key('billing-buy-$code')));
    await frames(tester);
  }

  group('SCR-30 plans', () {
    testWidgets('the plan held, the monthly packages and the button each '
        'tier allows', (tester) async {
      api.current = CurrentSubscription(
        tier: PlanTier.pro,
        packageCode: 'PRO_MONTHLY',
        packageName: 'PRO Monthly',
        startAt: DateTime.utc(2026, 12, 1),
        endAt: DateTime.utc(2026, 12, 31),
        bonusDays: 3,
      );
      await open(tester, '/subscription');
      expect(
        find.text('PRO Monthly, active until 31 Dec 2026'),
        findsOneWidget,
      );
      expect(
        find.text('Includes 3 bonus days from your previous plan'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('billing-package-FREE')), findsOneWidget);
      expect(find.byKey(const Key('billing-package-PRO_YEARLY')), findsNothing);
      await reach(tester, find.byKey(const Key('billing-package-PRO_MONTHLY')));
      expect(
        find.text('199,000 ₫ / 30 days', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Current plan'), findsOneWidget);
      // Free cannot be bought; PRO is renewed, PREMIUM upgraded.
      expect(find.byKey(const Key('billing-buy-FREE')), findsNothing);
      expect(find.text('Renew'), findsOneWidget);
      expect(find.text('Upgrade'), findsOneWidget);
      await tester.drag(
        find.byKey(const Key('billing-plans')),
        const Offset(0, 3000),
      );
      await frames(tester, 2);
      await tester.tap(find.text('Yearly'));
      await frames(tester, 2);
      await reach(tester, find.byKey(const Key('billing-package-PRO_YEARLY')));
      expect(
        find.byKey(const Key('billing-package-PRO_MONTHLY')),
        findsNothing,
      );
      expect(find.byKey(const Key('billing-package-FREE')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a lower tier says so and has no button', (tester) async {
      api.current = CurrentSubscription(
        tier: PlanTier.premium,
        packageName: 'PREMIUM Monthly',
        endAt: DateTime.utc(2026, 12, 31),
      );
      await open(tester, '/subscription');
      expect(find.byKey(const Key('billing-buy-PRO_MONTHLY')), findsNothing);
      expect(find.text('Lower than your plan'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a refused read shows its words and Retry', (tester) async {
      api.packagesError = const NetworkFailure();
      await open(tester, '/subscription');
      expect(find.byKey(const Key('billing-failure')), findsOneWidget);
      api.packagesError = null;
      await tester.tap(find.text('Try again'));
      await frames(tester);
      expect(find.byKey(const Key('billing-package-FREE')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a refused quote is a snackbar in the words of its code', (
      tester,
    ) async {
      api.quoteError = billingRefusal('SUBSCRIPTION_DOWNGRADE_REFUSED');
      await open(tester, '/subscription');
      await buy(tester, 'PRO_MONTHLY');
      expect(
        find.text('You cannot buy a lower plan while yours is active.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('billing-checkout')), findsNothing);
      await unmount(tester);
    });
  });

  group('confirmation', () {
    testWidgets('the quote, the gateway choice and paying open the gateway '
        'page with the signed form', (tester) async {
      api.quoteValue = OrderQuote(
        packageCode: 'PREMIUM_MONTHLY',
        orderType: OrderType.upgrade,
        amount: '320000',
        currency: 'VND',
        carriedValueVnd: '79000',
        bonusDays: 2,
        startAt: DateTime.utc(2026, 12, 6, 8),
        endAt: DateTime.utc(2027, 1, 5, 8),
      );
      api.current = CurrentSubscription(
        tier: PlanTier.pro,
        packageName: 'PRO Monthly',
        endAt: DateTime.utc(2026, 12, 31),
      );
      await open(tester, '/subscription');
      await buy(tester, 'PREMIUM_MONTHLY');
      expect(api.calls, contains('quote PREMIUM_MONTHLY'));
      expect(find.text('Confirm PREMIUM Monthly'), findsOneWidget);
      expect(find.text('320,000 ₫'), findsWidgets);
      expect(find.byKey(const Key('billing-quote-type')), findsOneWidget);
      expect(find.text('79,000 ₫'), findsOneWidget);
      expect(find.text('+2 days'), findsOneWidget);
      expect(find.text('30 days'), findsOneWidget);
      // Two gateways are on (VNPAY is off): the Trader picks.
      expect(find.byKey(const Key('billing-gateway-VNPAY')), findsNothing);
      await tester.tap(find.byKey(const Key('billing-gateway-SEPAY')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('billing-pay')));
      await frames(tester);
      expect(api.calls, contains('order PREMIUM_MONTHLY SEPAY'));
      expect(find.byType(PaymentScreen), findsOneWidget);
      expect(page.loaded?.post, isTrue);
      expect(page.loaded?.fields['signature'], 'abc=');
      await unmount(tester);
    });

    testWidgets('one gateway on: no choice; none on: paying is off', (
      tester,
    ) async {
      api.gatewayList = const [
        PaymentGateway(code: GatewayCode.momo, enabled: true),
        PaymentGateway(code: GatewayCode.sepay, enabled: false),
      ];
      await open(tester, '/subscription');
      await buy(tester, 'PRO_MONTHLY');
      expect(find.byKey(const Key('billing-gateway-MOMO')), findsNothing);
      await tester.tap(find.byKey(const Key('billing-pay')));
      await frames(tester);
      expect(api.calls, contains('order PRO_MONTHLY MOMO'));
      await unmount(tester);

      api.gatewayList = const [
        PaymentGateway(code: GatewayCode.sepay, enabled: false),
      ];
      await open(tester, '/subscription');
      await buy(tester, 'PRO_MONTHLY');
      expect(find.byKey(const Key('billing-no-gateway')), findsOneWidget);
      final pay = tester.widget<FilledButton>(
        find.byKey(const Key('billing-pay')),
      );
      expect(pay.onPressed, isNull);
      await unmount(tester);
    });

    testWidgets('MSG61: the order already waiting can be opened', (
      tester,
    ) async {
      api.createError = billingRefusal(
        'ORDER_ALREADY_PENDING',
        messageCode: 'MSG61',
        args: ['CP-OLD'],
      );
      api.orderAnswers = [orderOf(code: 'CP-OLD')];
      await open(tester, '/subscription');
      await buy(tester, 'PRO_MONTHLY');
      await tester.tap(find.byKey(const Key('billing-pay')));
      await frames(tester);
      expect(
        find.text(
          'You already have an order awaiting payment (CP-OLD). '
          'Finish it or wait until it expires.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('billing-open-pending')));
      await frames(tester);
      expect(find.byType(PaymentResultScreen), findsOneWidget);
      expect(api.calls, contains('order CP-OLD'));
      await unmount(tester);
    });
  });

  group('gateway page', () {
    Future<void> startPaying(WidgetTester tester) async {
      await open(tester, '/subscription');
      await buy(tester, 'PRO_MONTHLY');
      await tester.tap(find.byKey(const Key('billing-gateway-SEPAY')));
      await tester.tap(find.byKey(const Key('billing-pay')));
      await frames(tester);
      expect(find.byType(PaymentScreen), findsOneWidget);
    }

    testWidgets('the gateway pages load; the return address opens SCR-31 '
        'for its order', (tester) async {
      api.orderAnswers = [orderOf(status: OrderStatus.paid)];
      await startPaying(tester);
      expect(
        page.go('https://pay-sandbox.sepay.vn/v1/checkout/step2'),
        PaymentNavigation.allow,
      );
      expect(
        page.go(
          'http://localhost:5173/subscription/payment-result'
          '?orderCode=CP2612060001',
        ),
        PaymentNavigation.block,
      );
      await frames(tester);
      expect(find.byType(PaymentScreen), findsNothing);
      expect(find.byType(PaymentResultScreen), findsOneWidget);
      expect(find.text('Payment confirmed'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a wallet app address opens outside the app', (tester) async {
      await startPaying(tester);
      expect(page.go('momo://app?action=pay'), PaymentNavigation.block);
      await tester.pump();
      expect(web.opened, ['momo://app?action=pay']);
      expect(find.byType(PaymentScreen), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('closing asks; Cancel the payment cancels it at the gateway', (
      tester,
    ) async {
      await startPaying(tester);
      await tester.tap(find.byKey(const Key('billing-payment-close')));
      await frames(tester, 4);
      expect(find.text('Leave the payment?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('billing-leave-stay')));
      await frames(tester, 4);
      expect(find.byType(PaymentScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('billing-payment-close')));
      await frames(tester, 4);
      await tester.tap(find.byKey(const Key('billing-leave-cancel')));
      await frames(tester);
      expect(api.calls, contains('cancel CP2612060001'));
      expect(find.text('You cancelled the payment'), findsOneWidget);
      expect(
        find.text(
          'Payment was not completed. Your subscription has not been changed.',
        ),
        findsOneWidget,
      );
      await unmount(tester);
    });

    testWidgets('a page that did not load offers Retry', (tester) async {
      await startPaying(tester);
      page.fail!();
      await tester.pump();
      expect(find.byKey(const Key('billing-payment-failed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(find.byKey(const Key('fake-payment-page')), findsOneWidget);
      await unmount(tester);
    });
  });

  group('SCR-31 result', () {
    testWidgets('PENDING (MSG37) is read every 5 s until it is PAID (MSG35)', (
      tester,
    ) async {
      api.current = CurrentSubscription(
        tier: PlanTier.pro,
        packageName: 'PRO Monthly',
        startAt: DateTime.utc(2026, 12, 6, 8),
        endAt: DateTime.utc(2027, 1, 5, 8),
      );
      api.orderAnswers = [
        orderOf(),
        orderOf(),
        orderOf(status: OrderStatus.paid),
      ];
      await open(tester, '/subscription/payment-result?orderCode=CP2612060001');
      expect(find.text('Waiting for the payment confirmation'), findsOneWidget);
      expect(
        find.text(
          'We are confirming your payment with Bank transfer / QR. '
          'Please wait...',
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
      await frames(tester);
      expect(find.text('Payment confirmed'), findsOneWidget);
      expect(
        find.text(
          'Payment successful. Your PRO Monthly subscription is active from '
          '6 Dec 2026 until 5 Jan 2027.',
        ),
        findsOneWidget,
      );
      final reads = api.calls.where((c) => c == 'order CP2612060001').length;
      await tester.pump(const Duration(seconds: 15));
      // Settled: no more reads.
      expect(api.calls.where((c) => c == 'order CP2612060001').length, reads);
      await unmount(tester);
    });

    testWidgets('still PENDING after 2 minutes: slower words and Check again', (
      tester,
    ) async {
      await open(tester, '/subscription/payment-result?orderCode=CP2612060001');
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(seconds: 5));
      }
      await frames(tester);
      expect(
        find.text('The confirmation is taking longer than usual'),
        findsOneWidget,
      );
      final reads = api.calls.where((c) => c.startsWith('order CP')).length;
      // 1 first read + at most 24 beats in 120 s.
      expect(reads, lessThanOrEqualTo(25));
      await tester.pump(const Duration(seconds: 20));
      expect(api.calls.where((c) => c.startsWith('order CP')).length, reads);
      api.orderAnswers = [orderOf(status: OrderStatus.paid)];
      await tester.tap(find.byKey(const Key('billing-check-again')));
      await frames(tester);
      expect(find.text('Payment confirmed'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('SePay error, FAILED and EXPIRED say so without polling', (
      tester,
    ) async {
      await open(
        tester,
        '/subscription/payment-result?orderCode=CP2612060001&result=error',
      );
      expect(find.text('Payment failed'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      expect(api.calls.where((c) => c.startsWith('order CP')).length, 1);
      expect(api.calls.where((c) => c.startsWith('cancel')), isEmpty);
      await unmount(tester);

      api.orderAnswers = [orderOf(status: OrderStatus.expired)];
      await open(tester, '/subscription/payment-result?orderCode=CP2612060001');
      expect(find.text('Order expired'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('SePay cancelled asks the backend to cancel once; a paid '
        'order stays paid', (tester) async {
      api.cancelAnswer = orderOf(status: OrderStatus.paid);
      await open(
        tester,
        '/subscription/payment-result?orderCode=CP2612060001&result=cancelled',
      );
      expect(api.calls.where((c) => c.startsWith('cancel')).length, 1);
      expect(find.text('Payment confirmed'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('no order code, or an order not found', (tester) async {
      await open(tester, '/subscription/payment-result');
      expect(find.byKey(const Key('billing-result-missing')), findsOneWidget);
      await unmount(tester);

      api.orderError = billingRefusal(
        'RESOURCE_NOT_FOUND',
        status: 404,
        messageCode: 'MSG41',
      );
      await open(tester, '/subscription/payment-result?orderCode=NOPE');
      expect(find.byKey(const Key('billing-result-failure')), findsOneWidget);
      await unmount(tester);
    });
  });

  group('SCR-32 history', () {
    testWidgets('empty, then the orders with their status and times', (
      tester,
    ) async {
      await open(tester, '/subscription/payments');
      expect(find.text('No payments yet.'), findsOneWidget);
      await unmount(tester);

      api.history = [
        orderOf(
          code: 'CP2',
          status: OrderStatus.paid,
          paidAt: DateTime.utc(2026, 12, 6, 8, 3),
        ),
        orderOf(code: 'CP1', status: OrderStatus.failed),
      ];
      await open(tester, '/subscription/payments');
      expect(find.byKey(const Key('billing-order-CP2')), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.textContaining('Paid 6 Dec 2026'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('the next page loads as the list nears its end', (
      tester,
    ) async {
      api.history = [
        for (var i = 0; i < 30; i++)
          orderOf(code: 'CP$i', status: OrderStatus.paid),
      ];
      await open(tester, '/subscription/payments');
      expect(api.calls, contains('orders 1'));
      await tester.drag(
        find.byKey(const Key('billing-history-list')),
        const Offset(0, -3000),
      );
      await frames(tester);
      expect(api.calls, contains('orders 2'));
      await unmount(tester);
    });
  });

  group('entries', () {
    testWidgets('Account shows the plan held and opens SCR-30', (tester) async {
      api.current = CurrentSubscription(
        tier: PlanTier.pro,
        packageName: 'PRO Monthly',
        endAt: DateTime.utc(2026, 12, 31),
      );
      await open(tester, '/account');
      expect(find.text('PRO Monthly · until 31 Dec 2026'), findsOneWidget);
      await tester.tap(find.byKey(const Key('open-subscription')));
      await frames(tester);
      expect(find.byKey(const Key('billing-plans')), findsOneWidget);
      expect(web.opened, isEmpty);
      await unmount(tester);
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: SCR-30…32 do not overflow', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360 * 3, 760 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      api.current = CurrentSubscription(
        tier: PlanTier.pro,
        packageName: 'PRO Monthly with a much longer package name',
        endAt: DateTime.utc(2026, 12, 31),
        bonusDays: 12,
      );
      api.history = [
        orderOf(
          code: 'CP2612060001',
          status: OrderStatus.paid,
          packageName: 'PREMIUM Yearly with a much longer package name',
          paidAt: DateTime.utc(2026, 12, 6, 8, 3),
        ),
      ];
      api.quoteValue = OrderQuote(
        packageCode: 'PREMIUM_MONTHLY',
        orderType: OrderType.upgrade,
        amount: '1234567890',
        currency: 'VND',
        carriedValueVnd: '79000',
        bonusDays: 2,
        startAt: DateTime.utc(2026, 12, 6, 8),
        endAt: DateTime.utc(2027, 1, 5, 8),
      );
      await open(tester, '/subscription', brightness: brightness);
      expect(tester.takeException(), isNull);
      await buy(tester, 'PREMIUM_MONTHLY');
      expect(find.byKey(const Key('billing-checkout')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);

      await open(
        tester,
        '/subscription/payment-result?orderCode=CP2612060001',
        brightness: brightness,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);

      await open(tester, '/subscription/payments', brightness: brightness);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }
}
