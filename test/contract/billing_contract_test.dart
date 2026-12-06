// T-160: the requests of SCR-30…32 against BillingController
// `/api/v1/billing` on backend `origin/develop` `0631362b`: packages,
// gateways, the plan held, quote, order, history, one order and cancel, and
// the decoders of their responses (`PackageResponse`, `GatewayResponse`,
// `SubscriptionResponse`, `QuoteResponse`, `CreateOrderResponse`,
// `OrderResponse`, `PageResponse`).
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/features/subscription/data/billing_api.dart';
import 'package:cryptopilot_mobile/features/subscription/domain/billing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

Map<String, Object?> package({
  String code = 'PRO_MONTHLY',
  String tier = 'PRO',
  Object? price = '199000',
  Object? durationDays = 30,
  Object? watchlistMax = 50,
}) => {
  'code': code,
  'name': 'PRO Monthly',
  'tier': tier,
  'price': price,
  'currency': 'VND',
  'durationDays': durationDays,
  'purchasable': true,
  'futuresAnalysis': true,
  'scoreComponents': true,
  'activePlanMax': 10,
  'watchlistMax': watchlistMax,
  'activeAlertMax': null,
  'indicatorAlert': true,
  'externalAlertChannels': true,
  'advancedPerformance': true,
  'newsAiInsight': true,
  'aiDailyQuota': 30,
  'aiPerformanceContext': false,
  'videoPost': false,
};

Map<String, Object?> order({
  String code = 'CP2612060001',
  String status = 'PENDING',
  Object? paidAt,
  String gateway = 'SEPAY',
}) => {
  'orderCode': code,
  'packageCode': 'PRO_MONTHLY',
  'packageName': 'PRO Monthly',
  'orderType': 'NEW',
  'amount': '199000',
  'currency': 'VND',
  'gateway': gateway,
  'status': status,
  'createdAt': '2026-12-06T08:00:00Z',
  'expiresAt': '2026-12-06T08:15:00Z',
  'paidAt': paidAt,
};

void main() {
  late Contract c;
  late DioBillingApi api;

  setUp(() {
    c = Contract();
    api = DioBillingApi(c.dio);
  });

  group('requests', () {
    test('packages, gateways and the plan held are plain GETs', () async {
      expectRequest(
        await c.sent(api.packages, body: [package()]),
        'GET',
        'billing/packages',
      );
      expectRequest(
        await c.sent(
          api.gateways,
          body: [
            {'code': 'SEPAY', 'enabled': true},
          ],
        ),
        'GET',
        'billing/gateways',
      );
      expectRequest(
        await c.sent(api.subscription, body: {'tier': 'FREE'}),
        'GET',
        'billing/subscription',
      );
    });

    test('a quote and an order send the package and the gateway', () async {
      expectRequest(
        await c.sent(
          () => api.quote('PRO_MONTHLY'),
          body: {
            'packageCode': 'PRO_MONTHLY',
            'orderType': 'UPGRADE',
            'amount': '120000',
            'currency': 'VND',
            'carriedValueVnd': '79000',
            'bonusDays': 0,
            'startAt': '2026-12-06T08:00:00Z',
            'endAt': '2027-01-05T08:00:00Z',
          },
        ),
        'POST',
        'billing/orders/quote',
        data: {'packageCode': 'PRO_MONTHLY'},
      );
      expectRequest(
        await c.sent(
          () => api.createOrder('PRO_MONTHLY', GatewayCode.momo),
          status: 201,
          body: {
            'order': order(gateway: 'MOMO'),
            'checkout': {
              'method': 'GET',
              'url': 'https://test-payment.momo.vn/v2/gateway/pay?t=1',
              'fields': <String, Object?>{},
            },
          },
        ),
        'POST',
        'billing/orders',
        data: {'packageCode': 'PRO_MONTHLY', 'gateway': 'MOMO'},
      );
    });

    test('the history pages; one order and its cancel are by code', () async {
      expectRequest(
        await c.sent(
          () => api.orders(page: 2),
          body: {
            'items': [order(status: 'PAID', paidAt: '2026-12-06T08:03:00Z')],
            'page': 2,
            'pageSize': 20,
            'total': 21,
          },
        ),
        'GET',
        'billing/orders',
        query: {'page': 2, 'pageSize': 20},
      );
      expectRequest(
        await c.sent(() => api.order('CP 1'), body: order()),
        'GET',
        'billing/orders/CP%201',
      );
      expectRequest(
        await c.sent(
          () => api.cancelOrder('CP2612060001'),
          body: order(status: 'FAILED'),
        ),
        'POST',
        'billing/orders/CP2612060001/cancel',
      );
    });
  });

  group('refusals keep their code and MSG', () {
    test('quote and order refusals', () async {
      await c.refused(
        () => api.quote('PRO_MONTHLY'),
        status: 409,
        code: 'SUBSCRIPTION_DOWNGRADE_REFUSED',
        messageCode: 'MSG43',
      );
      await c.refused(
        () => api.createOrder('PRO_MONTHLY', GatewayCode.sepay),
        status: 409,
        code: 'ORDER_ALREADY_PENDING',
        messageCode: 'MSG61',
      );
      await c.refused(
        () => api.createOrder('PRO_MONTHLY', GatewayCode.sepay),
        status: 503,
        code: 'PAYMENT_GATEWAY_UNAVAILABLE',
        messageCode: 'MSG43',
      );
      await c.refused(
        () => api.order('NOPE'),
        status: 404,
        code: 'RESOURCE_NOT_FOUND',
        messageCode: 'MSG41',
      );
    });
  });

  group('decoders', () {
    test('a package keeps decimals as text and null limits', () {
      final p = decodePackage(package());
      expect(p.tier, PlanTier.pro);
      expect(p.price, '199000');
      expect(p.durationDays, 30);
      expect(p.activeAlertMax, isNull);
      expect(p.aiDailyQuota, 30);
      final free = decodePackage(
        package(code: 'FREE', tier: 'FREE', price: '0', durationDays: null),
      );
      expect(free.durationDays, isNull);
    });

    test('bad shapes are refused', () {
      expect(
        () => decodePackage(package(tier: 'GOLD')),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodePackage(package(price: 199000)),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodePackage(package(watchlistMax: '50')),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeOrder(order(status: 'REFUNDED')),
        throwsA(isA<DecodeException>()),
      );
      expect(() => decodePackages({}), throwsA(isA<DecodeException>()));
    });

    test('the plan held on FREE has nothing else', () {
      final free = decodeSubscription({
        'tier': 'FREE',
        'packageCode': null,
        'packageName': null,
        'startAt': null,
        'endAt': null,
        'carriedValueVnd': null,
        'bonusDays': null,
      });
      expect(free.tier, PlanTier.free);
      expect(free.endAt, isNull);
      final pro = decodeSubscription({
        'tier': 'PRO',
        'packageCode': 'PRO_MONTHLY',
        'packageName': 'PRO Monthly',
        'startAt': '2026-12-06T08:00:00Z',
        'endAt': '2027-01-05T08:00:00Z',
        'carriedValueVnd': '0',
        'bonusDays': 3,
      });
      expect(pro.endAt, DateTime.utc(2027, 1, 5, 8));
      expect(pro.bonusDays, 3);
    });

    test('a POST checkout keeps its signed fields as given', () {
      final created = decodeCreatedOrder({
        'order': order(),
        'checkout': {
          'method': 'POST',
          'url': 'https://pay-sandbox.sepay.vn/v1/checkout/init',
          'fields': {'order_amount': '199000', 'signature': 'abc='},
        },
      });
      expect(created.checkout.post, isTrue);
      expect(created.checkout.fields, {
        'order_amount': '199000',
        'signature': 'abc=',
      });
      expect(created.order.status, OrderStatus.pending);
    });

    test('a checkout to a non-web address or an odd method is refused', () {
      for (final checkout in [
        {
          'method': 'GET',
          'url': 'javascript:alert(1)',
          'fields': <String, Object?>{},
        },
        {'method': 'GET', 'url': 'momo://pay', 'fields': <String, Object?>{}},
        {
          'method': 'PUT',
          'url': 'https://pay.example/x',
          'fields': <String, Object?>{},
        },
        {
          'method': 'POST',
          'url': 'https://pay.example/x',
          'fields': {'amount': 1},
        },
      ]) {
        expect(
          () => decodeCheckout(checkout),
          throwsA(isA<DecodeException>()),
          reason: '$checkout',
        );
      }
    });

    test('a refused body shows as MSG43', () async {
      await c.rejected(api.subscription);
      await c.rejected(() => api.orders(), body: {'items': 'x'});
    });
  });

  group('the gateway sends the Trader back', () {
    test('the return path with an order code is read on any host', () {
      final back = paymentReturnOf(
        Uri.parse(
          'http://localhost:5173/subscription/payment-result?orderCode=CP1',
        ),
      );
      expect(back?.orderCode, 'CP1');
      expect(back?.result, isNull);
      expect(
        paymentReturnOf(
          Uri.parse(
            'https://cryptopilot.vn/subscription/payment-result/'
            '?orderCode=CP1&result=cancelled',
          ),
        )?.result,
        GatewayResult.cancelled,
      );
      expect(
        paymentReturnOf(
          Uri.parse(
            'https://x.vn/subscription/payment-result?orderCode=CP1&result=error',
          ),
        )?.result,
        GatewayResult.error,
      );
    });

    test('any other page, or no order code, is not a return', () {
      for (final address in [
        'https://pay-sandbox.sepay.vn/v1/checkout/init',
        'https://x.vn/subscription/payment-result',
        'https://x.vn/subscription/payment-result?orderCode=%20',
        'https://x.vn/subscription?orderCode=CP1',
        'momo://subscription/payment-result?orderCode=CP1',
      ]) {
        expect(paymentReturnOf(Uri.parse(address)), isNull, reason: address);
      }
    });

    test('the card action follows the plan held', () {
      SubscriptionPackage p(String tier, {bool purchasable = true}) =>
          decodePackage({...package(tier: tier), 'purchasable': purchasable});
      expect(packageAction(p('FREE'), PlanTier.free), PackageAction.current);
      expect(packageAction(p('FREE'), PlanTier.pro), PackageAction.none);
      expect(packageAction(p('PRO'), PlanTier.free), PackageAction.choose);
      expect(packageAction(p('PRO'), PlanTier.pro), PackageAction.renew);
      expect(packageAction(p('PREMIUM'), PlanTier.pro), PackageAction.upgrade);
      expect(packageAction(p('PRO'), PlanTier.premium), PackageAction.lower);
      expect(
        packageAction(p('PREMIUM', purchasable: false), PlanTier.free),
        PackageAction.none,
      );
    });
  });
}
