import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/errors/api_problem.dart';
import 'package:cryptopilot_mobile/features/subscription/data/billing_api.dart';
import 'package:cryptopilot_mobile/features/subscription/domain/billing.dart';

SubscriptionPackage packageOf({
  String code = 'PRO_MONTHLY',
  String name = 'PRO Monthly',
  PlanTier tier = PlanTier.pro,
  String price = '199000',
  int? durationDays = 30,
  bool purchasable = true,
  bool futures = true,
}) => SubscriptionPackage(
  code: code,
  name: name,
  tier: tier,
  price: price,
  currency: 'VND',
  durationDays: durationDays,
  purchasable: purchasable,
  futuresAnalysis: futures,
  scoreComponents: futures,
  activePlanMax: tier == PlanTier.free ? 1 : 10,
  watchlistMax: tier == PlanTier.free ? 10 : null,
  activeAlertMax: tier == PlanTier.free ? 3 : 50,
  indicatorAlert: futures,
  externalAlertChannels: futures,
  advancedPerformance: futures,
  aiDailyQuota: tier == PlanTier.free ? 0 : 30,
  aiPerformanceContext: tier == PlanTier.premium,
  videoPost: tier == PlanTier.premium,
);

final defaultPackages = [
  packageOf(
    code: 'FREE',
    name: 'Free',
    tier: PlanTier.free,
    price: '0',
    durationDays: null,
    futures: false,
  ),
  packageOf(),
  packageOf(
    code: 'PREMIUM_MONTHLY',
    name: 'PREMIUM Monthly',
    tier: PlanTier.premium,
    price: '399000',
  ),
  packageOf(
    code: 'PRO_YEARLY',
    name: 'PRO Yearly',
    price: '1990000',
    durationDays: 365,
  ),
];

SubscriptionOrder orderOf({
  String code = 'CP2612060001',
  OrderStatus status = OrderStatus.pending,
  OrderType type = OrderType.newPlan,
  GatewayCode gateway = GatewayCode.sepay,
  String packageName = 'PRO Monthly',
  DateTime? createdAt,
  DateTime? paidAt,
}) => SubscriptionOrder(
  orderCode: code,
  packageCode: 'PRO_MONTHLY',
  packageName: packageName,
  orderType: type,
  amount: '199000',
  currency: 'VND',
  gateway: gateway,
  status: status,
  createdAt: createdAt ?? DateTime.utc(2026, 12, 6, 8),
  expiresAt: DateTime.utc(2026, 12, 6, 8, 15),
  paidAt: paidAt,
);

ProblemFailure billingRefusal(
  String code, {
  int status = 409,
  String messageCode = 'MSG43',
  List<String> args = const [],
}) => ProblemFailure(
  ApiProblem(
    status: status,
    code: code,
    messageCode: messageCode,
    messageArgs: args,
  ),
);

/// `BillingController` in memory: every call is recorded in [calls].
class FakeBillingApi implements BillingApi {
  List<SubscriptionPackage> packageList = defaultPackages;
  List<PaymentGateway> gatewayList = const [
    PaymentGateway(code: GatewayCode.momo, enabled: true),
    PaymentGateway(code: GatewayCode.sepay, enabled: true),
    PaymentGateway(code: GatewayCode.vnpay, enabled: false),
  ];
  CurrentSubscription current = CurrentSubscription.free;
  OrderQuote? quoteValue;
  Object? quoteError;
  Object? createError;
  Object? packagesError;
  Object? orderError;
  Object? cancelError;

  /// What each read of an order answers, in turn; the last one repeats.
  List<SubscriptionOrder> orderAnswers = [orderOf()];
  SubscriptionOrder? cancelAnswer;

  /// The history, all pages.
  List<SubscriptionOrder> history = [];

  Checkout checkout = Checkout(
    post: true,
    url: Uri.parse('https://pay-sandbox.sepay.vn/v1/checkout/init'),
    fields: const {'order_amount': '199000', 'signature': 'abc='},
  );

  final List<String> calls = [];
  int _orderReads = 0;

  @override
  Future<List<SubscriptionPackage>> packages() async {
    calls.add('packages');
    if (packagesError != null) throw packagesError!;
    return packageList;
  }

  @override
  Future<List<PaymentGateway>> gateways() async {
    calls.add('gateways');
    return gatewayList;
  }

  @override
  Future<CurrentSubscription> subscription() async {
    calls.add('subscription');
    return current;
  }

  @override
  Future<OrderQuote> quote(String packageCode) async {
    calls.add('quote $packageCode');
    if (quoteError != null) throw quoteError!;
    return quoteValue ??
        OrderQuote(
          packageCode: packageCode,
          orderType: OrderType.newPlan,
          amount: '199000',
          currency: 'VND',
          carriedValueVnd: '0',
          bonusDays: 0,
          startAt: DateTime.utc(2026, 12, 6, 8),
          endAt: DateTime.utc(2027, 1, 5, 8),
        );
  }

  @override
  Future<CreatedOrder> createOrder(
    String packageCode,
    GatewayCode gateway,
  ) async {
    calls.add('order $packageCode ${gateway.wire}');
    if (createError != null) throw createError!;
    return CreatedOrder(
      order: orderOf(gateway: gateway),
      checkout: checkout,
    );
  }

  @override
  Future<OrderPage> orders({int page = 1, int pageSize = 20}) async {
    calls.add('orders $page');
    final from = (page - 1) * pageSize;
    return OrderPage(
      items: history.skip(from).take(pageSize).toList(),
      page: page,
      total: history.length,
    );
  }

  @override
  Future<SubscriptionOrder> order(String orderCode) async {
    calls.add('order $orderCode');
    if (orderError != null) throw orderError!;
    final answer = orderAnswers[_orderReads.clamp(0, orderAnswers.length - 1)];
    _orderReads++;
    return answer;
  }

  @override
  Future<SubscriptionOrder> cancelOrder(String orderCode) async {
    calls.add('cancel $orderCode');
    if (cancelError != null) throw cancelError!;
    return cancelAnswer ?? orderOf(status: OrderStatus.failed);
  }
}
