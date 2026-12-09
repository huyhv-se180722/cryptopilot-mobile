import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';

/// The plan tiers of SRS Table 3.1, lowest first (`PlanTier`).
enum PlanTier {
  free('FREE'),
  pro('PRO'),
  premium('PREMIUM');

  const PlanTier(this.wire);

  final String wire;

  static PlanTier decode(String value) => values.firstWhere(
    (tier) => tier.wire == value,
    orElse: () => throw DecodeException('tier $value is unknown'),
  );
}

/// The payment gateways (`GatewayCode`, D-148); VNPAY takes no new orders.
enum GatewayCode {
  vnpay('VNPAY'),
  momo('MOMO'),
  sepay('SEPAY');

  const GatewayCode(this.wire);

  final String wire;

  static GatewayCode decode(String value) => values.firstWhere(
    (code) => code.wire == value,
    orElse: () => throw DecodeException('gateway $value is unknown'),
  );
}

/// What buying a package does to the plan held (BR-55, BR-63).
enum OrderType {
  newPlan('NEW'),
  renew('RENEW'),
  upgrade('UPGRADE');

  const OrderType(this.wire);

  final String wire;

  static OrderType decode(String value) => values.firstWhere(
    (type) => type.wire == value,
    orElse: () => throw DecodeException('order type $value is unknown'),
  );
}

/// An order's state (BR-53, BR-54).
enum OrderStatus {
  pending('PENDING'),
  paid('PAID'),
  failed('FAILED'),
  expired('EXPIRED');

  const OrderStatus(this.wire);

  final String wire;

  bool get settled => this != pending;

  static OrderStatus decode(String value) => values.firstWhere(
    (status) => status.wire == value,
    orElse: () => throw DecodeException('order status $value is unknown'),
  );
}

/// A package of SCR-30 with the entitlements of its tier (BR-62); a null
/// limit is unlimited.
@immutable
class SubscriptionPackage {
  const SubscriptionPackage({
    required this.code,
    required this.name,
    required this.tier,
    required this.price,
    required this.currency,
    required this.durationDays,
    required this.purchasable,
    required this.futuresAnalysis,
    required this.scoreComponents,
    required this.activePlanMax,
    required this.watchlistMax,
    required this.activeAlertMax,
    required this.indicatorAlert,
    required this.externalAlertChannels,
    required this.advancedPerformance,
    required this.aiDailyQuota,
    required this.aiPerformanceContext,
    required this.videoPost,
  });

  final String code;
  final String name;
  final PlanTier tier;

  /// A decimal text in [currency] (VND).
  final String price;
  final String currency;

  /// Null for FREE, which never ends.
  final int? durationDays;
  final bool purchasable;
  final bool futuresAnalysis;
  final bool scoreComponents;
  final int? activePlanMax;
  final int? watchlistMax;
  final int? activeAlertMax;
  final bool indicatorAlert;
  final bool externalAlertChannels;
  final bool advancedPerformance;
  final int aiDailyQuota;
  final bool aiPerformanceContext;
  final bool videoPost;
}

/// A payment gateway and whether it takes new orders now.
@immutable
class PaymentGateway {
  const PaymentGateway({required this.code, required this.enabled});

  final GatewayCode code;
  final bool enabled;
}

/// The plan held now (`GET /billing/subscription`); on FREE every other
/// field is null.
@immutable
class CurrentSubscription {
  const CurrentSubscription({
    required this.tier,
    this.packageCode,
    this.packageName,
    this.startAt,
    this.endAt,
    this.carriedValueVnd,
    this.bonusDays,
  });

  static const free = CurrentSubscription(tier: PlanTier.free);

  final PlanTier tier;
  final String? packageCode;
  final String? packageName;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? carriedValueVnd;
  final int? bonusDays;
}

/// What buying a package would do if paid now; worked out again on payment.
@immutable
class OrderQuote {
  const OrderQuote({
    required this.packageCode,
    required this.orderType,
    required this.amount,
    required this.currency,
    required this.carriedValueVnd,
    required this.bonusDays,
    required this.startAt,
    required this.endAt,
  });

  final String packageCode;
  final OrderType orderType;
  final String amount;
  final String currency;
  final String carriedValueVnd;
  final int bonusDays;
  final DateTime startAt;
  final DateTime endAt;
}

/// An order of the caller (SCR-31, SCR-32).
@immutable
class SubscriptionOrder {
  const SubscriptionOrder({
    required this.orderCode,
    required this.packageCode,
    required this.packageName,
    required this.orderType,
    required this.amount,
    required this.currency,
    required this.gateway,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.paidAt,
  });

  final String orderCode;
  final String packageCode;
  final String packageName;
  final OrderType orderType;
  final String amount;
  final String currency;
  final GatewayCode gateway;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? paidAt;
}

/// The way to the gateway's payment page: open [url] for a GET, or post
/// [fields] to it as a form for a POST. The fields are signed: sent as given.
@immutable
class Checkout {
  const Checkout({required this.post, required this.url, required this.fields});

  final bool post;
  final Uri url;
  final Map<String, String> fields;
}

/// A new PENDING order and its checkout.
@immutable
class CreatedOrder {
  const CreatedOrder({required this.order, required this.checkout});

  final SubscriptionOrder order;
  final Checkout checkout;
}

/// One page of the payment history, newest first.
@immutable
class OrderPage {
  const OrderPage({
    required this.items,
    required this.page,
    required this.total,
  });

  final List<SubscriptionOrder> items;
  final int page;
  final int total;
}

/// What the Trader's card button may do for a Trader holding [held] (as the
/// web's `packageAction`; the backend refuses a lower tier too).
enum PackageAction { current, choose, renew, upgrade, lower, none }

PackageAction packageAction(SubscriptionPackage package, PlanTier held) {
  if (package.tier == PlanTier.free) {
    return held == PlanTier.free ? PackageAction.current : PackageAction.none;
  }
  if (!package.purchasable) return PackageAction.none;
  if (package.tier.index < held.index) return PackageAction.lower;
  if (package.tier == held) return PackageAction.renew;
  return held == PlanTier.free ? PackageAction.choose : PackageAction.upgrade;
}

/// A yearly package lasts this many days (as the web's period switch).
const yearDays = 365;

// ---- decoders ------------------------------------------------------------

String _decimal(Map<String, Object?> json, String key) {
  final text = readString(json, key);
  if (Decimal.tryParse(text) == null) {
    throw DecodeException('$key is not a decimal');
  }
  return text;
}

String? _optionalDecimal(Map<String, Object?> json, String key) =>
    json[key] == null ? null : _decimal(json, key);

int _int(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw DecodeException('$key is not a whole number');
}

int? _optionalInt(Map<String, Object?> json, String key) =>
    json[key] == null ? null : _int(json, key);

DateTime? _optionalInstant(Map<String, Object?> json, String key) =>
    json[key] == null ? null : readInstant(json, key);

List<Object?> _list(Object? body, String what) {
  if (body is List) return body;
  throw DecodeException('$what is not a list');
}

SubscriptionPackage decodePackage(Object? body) {
  final json = asJsonObject(body, 'package');
  return SubscriptionPackage(
    code: readString(json, 'code'),
    name: readString(json, 'name'),
    tier: PlanTier.decode(readString(json, 'tier')),
    price: _decimal(json, 'price'),
    currency: readString(json, 'currency'),
    durationDays: _optionalInt(json, 'durationDays'),
    purchasable: readBool(json, 'purchasable'),
    futuresAnalysis: readBool(json, 'futuresAnalysis'),
    scoreComponents: readBool(json, 'scoreComponents'),
    activePlanMax: _optionalInt(json, 'activePlanMax'),
    watchlistMax: _optionalInt(json, 'watchlistMax'),
    activeAlertMax: _optionalInt(json, 'activeAlertMax'),
    indicatorAlert: readBool(json, 'indicatorAlert'),
    externalAlertChannels: readBool(json, 'externalAlertChannels'),
    advancedPerformance: readBool(json, 'advancedPerformance'),
    aiDailyQuota: _int(json, 'aiDailyQuota'),
    aiPerformanceContext: readBool(json, 'aiPerformanceContext'),
    videoPost: readBool(json, 'videoPost'),
  );
}

List<SubscriptionPackage> decodePackages(Object? body) => [
  for (final item in _list(body, 'packages')) decodePackage(item),
];

List<PaymentGateway> decodeGateways(Object? body) => [
  for (final item in _list(body, 'gateways'))
    () {
      final json = asJsonObject(item, 'gateway');
      return PaymentGateway(
        code: GatewayCode.decode(readString(json, 'code')),
        enabled: readBool(json, 'enabled'),
      );
    }(),
];

CurrentSubscription decodeSubscription(Object? body) {
  final json = asJsonObject(body, 'subscription');
  return CurrentSubscription(
    tier: PlanTier.decode(readString(json, 'tier')),
    packageCode: readOptionalString(json, 'packageCode'),
    packageName: readOptionalString(json, 'packageName'),
    startAt: _optionalInstant(json, 'startAt'),
    endAt: _optionalInstant(json, 'endAt'),
    carriedValueVnd: _optionalDecimal(json, 'carriedValueVnd'),
    bonusDays: _optionalInt(json, 'bonusDays'),
  );
}

OrderQuote decodeQuote(Object? body) {
  final json = asJsonObject(body, 'quote');
  return OrderQuote(
    packageCode: readString(json, 'packageCode'),
    orderType: OrderType.decode(readString(json, 'orderType')),
    amount: _decimal(json, 'amount'),
    currency: readString(json, 'currency'),
    carriedValueVnd: _decimal(json, 'carriedValueVnd'),
    bonusDays: _int(json, 'bonusDays'),
    startAt: readInstant(json, 'startAt'),
    endAt: readInstant(json, 'endAt'),
  );
}

SubscriptionOrder decodeOrder(Object? body) {
  final json = asJsonObject(body, 'order');
  return SubscriptionOrder(
    orderCode: readString(json, 'orderCode'),
    packageCode: readString(json, 'packageCode'),
    packageName: readString(json, 'packageName'),
    orderType: OrderType.decode(readString(json, 'orderType')),
    amount: _decimal(json, 'amount'),
    currency: readString(json, 'currency'),
    gateway: GatewayCode.decode(readString(json, 'gateway')),
    status: OrderStatus.decode(readString(json, 'status')),
    createdAt: readInstant(json, 'createdAt'),
    expiresAt: readInstant(json, 'expiresAt'),
    paidAt: _optionalInstant(json, 'paidAt'),
  );
}

/// The checkout of a new order: GET or POST to an absolute http(s) address,
/// with string fields only (a POST form is signed by the backend).
Checkout decodeCheckout(Object? body) {
  final json = asJsonObject(body, 'checkout');
  final method = readString(json, 'method');
  if (method != 'GET' && method != 'POST') {
    throw DecodeException('checkout method $method is unknown');
  }
  final url = Uri.tryParse(readString(json, 'url'));
  if (url == null ||
      !url.hasAuthority ||
      (url.scheme != 'https' && url.scheme != 'http')) {
    throw const DecodeException('checkout url is not an http(s) address');
  }
  final raw = json['fields'];
  final fields = <String, String>{};
  if (raw != null) {
    final map = asJsonObject(raw, 'checkout fields');
    for (final entry in map.entries) {
      final value = entry.value;
      if (value is! String) {
        throw DecodeException('checkout field ${entry.key} is not a string');
      }
      fields[entry.key] = value;
    }
  }
  return Checkout(post: method == 'POST', url: url, fields: fields);
}

CreatedOrder decodeCreatedOrder(Object? body) {
  final json = asJsonObject(body, 'created order');
  return CreatedOrder(
    order: decodeOrder(json['order']),
    checkout: decodeCheckout(json['checkout']),
  );
}

OrderPage decodeOrderPage(Object? body) {
  final json = asJsonObject(body, 'order page');
  final items = _list(json['items'], 'items');
  final page = _int(json, 'page');
  final total = _int(json, 'total');
  if (page < 1 || total < 0) throw const DecodeException('bad paging');
  return OrderPage(
    items: [for (final item in items) decodeOrder(item)],
    page: page,
    total: total,
  );
}

// ---- the gateway's way back ------------------------------------------------

/// The path of the return address the backend gives every gateway
/// (`BillingProperties.returnUrl`, D-147). Its host is the backend's
/// `PUBLIC_BASE_URL`, which need not be the app's web address, so only the
/// path is matched: the address proves nothing anyway, the order is read.
const paymentReturnPath = '/subscription/payment-result';

/// What SePay adds to the return address when its page did not take the
/// payment (`SePayGateway.RESULT_CANCELLED`, `RESULT_ERROR`).
enum GatewayResult { cancelled, error }

/// The order a gateway sent the Trader back for, and what it said.
@immutable
class PaymentReturn {
  const PaymentReturn({required this.orderCode, this.result});

  final String orderCode;
  final GatewayResult? result;

  @override
  bool operator ==(Object other) =>
      other is PaymentReturn &&
      other.orderCode == orderCode &&
      other.result == result;

  @override
  int get hashCode => Object.hash(orderCode, result);
}

/// The return of [address], or null when it is any other page.
PaymentReturn? paymentReturnOf(Uri address) {
  if (address.scheme != 'http' && address.scheme != 'https') return null;
  final path = address.path.endsWith('/')
      ? address.path.substring(0, address.path.length - 1)
      : address.path;
  if (path != paymentReturnPath) return null;
  return paymentReturnFrom(address.queryParameters);
}

/// The order and the gateway's word in the query of SCR-31; null without an
/// order code.
PaymentReturn? paymentReturnFrom(Map<String, String> query) {
  final code = query['orderCode']?.trim() ?? '';
  if (code.isEmpty) return null;
  return PaymentReturn(
    orderCode: code,
    result: switch (query['result']) {
      'cancelled' => GatewayResult.cancelled,
      'error' => GatewayResult.error,
      _ => null,
    },
  );
}
