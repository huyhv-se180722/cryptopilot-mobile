import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';
import '../domain/billing.dart';

/// `BillingController` (`/api/v1/billing`, checked on backend develop
/// `0631362b`): the packages, the gateways, the plan held, and the Trader's
/// payment orders (SCR-30…32, D-147, D-148).
abstract interface class BillingApi {
  /// FREE and every paid package on sale, lowest tier first.
  Future<List<SubscriptionPackage>> packages();

  /// The gateways and whether each takes new orders now.
  Future<List<PaymentGateway>> gateways();

  /// The plan held now; FREE when none.
  Future<CurrentSubscription> subscription();

  /// What buying [packageCode] would do: 409 `PACKAGE_NOT_ON_SALE` or
  /// `SUBSCRIPTION_DOWNGRADE_REFUSED`, 404 MSG41.
  Future<OrderQuote> quote(String packageCode);

  /// A PENDING order and its checkout: 409 as [quote] plus
  /// `PAYMENT_GATEWAY_DISABLED` and `ORDER_ALREADY_PENDING` (MSG61), 503
  /// `PAYMENT_GATEWAY_UNAVAILABLE`.
  Future<CreatedOrder> createOrder(String packageCode, GatewayCode gateway);

  /// One page of PAID and FAILED orders, newest first.
  Future<OrderPage> orders({int page = 1, int pageSize = 20});

  /// One of the caller's orders, any status: 404 MSG41.
  Future<SubscriptionOrder> order(String orderCode);

  /// Asks the backend to cancel the order at its gateway; returns the order
  /// afterwards (PAID, FAILED or still PENDING). 503 when the gateway is down.
  Future<SubscriptionOrder> cancelOrder(String orderCode);
}

class DioBillingApi implements BillingApi {
  const DioBillingApi(this._dio);

  final Dio _dio;

  @override
  Future<List<SubscriptionPackage>> packages() =>
      apiCall(() => _dio.get<Object?>('billing/packages'), decodePackages);

  @override
  Future<List<PaymentGateway>> gateways() =>
      apiCall(() => _dio.get<Object?>('billing/gateways'), decodeGateways);

  @override
  Future<CurrentSubscription> subscription() => apiCall(
    () => _dio.get<Object?>('billing/subscription'),
    decodeSubscription,
  );

  @override
  Future<OrderQuote> quote(String packageCode) => apiCall(
    () => _dio.post<Object?>(
      'billing/orders/quote',
      data: {'packageCode': packageCode},
    ),
    decodeQuote,
  );

  @override
  Future<CreatedOrder> createOrder(String packageCode, GatewayCode gateway) =>
      apiCall(
        () => _dio.post<Object?>(
          'billing/orders',
          data: {'packageCode': packageCode, 'gateway': gateway.wire},
        ),
        decodeCreatedOrder,
      );

  @override
  Future<OrderPage> orders({int page = 1, int pageSize = 20}) => apiCall(
    () => _dio.get<Object?>(
      'billing/orders',
      queryParameters: {'page': page, 'pageSize': pageSize},
    ),
    decodeOrderPage,
  );

  @override
  Future<SubscriptionOrder> order(String orderCode) => apiCall(
    () => _dio.get<Object?>('billing/orders/${Uri.encodeComponent(orderCode)}'),
    decodeOrder,
  );

  @override
  Future<SubscriptionOrder> cancelOrder(String orderCode) => apiCall(
    () => _dio.post<Object?>(
      'billing/orders/${Uri.encodeComponent(orderCode)}/cancel',
    ),
    decodeOrder,
  );
}

final billingApiProvider = Provider<BillingApi>(
  (ref) => DioBillingApi(ref.watch(apiDioProvider)),
);
