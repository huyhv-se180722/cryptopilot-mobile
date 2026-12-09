import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../../../core/state/poll_gate.dart';
import '../data/billing_api.dart';
import '../domain/billing.dart';

/// The packages of SCR-30, lowest tier first.
final billingPackagesProvider =
    FutureProvider.autoDispose<List<SubscriptionPackage>>(
      (ref) => ref.read(billingApiProvider).packages(),
    );

/// The gateways and whether each takes new orders now.
final billingGatewaysProvider =
    FutureProvider.autoDispose<List<PaymentGateway>>(
      (ref) => ref.read(billingApiProvider).gateways(),
    );

/// The plan held now (SCR-30 header, the Account row, SCR-31 when paid).
final currentSubscriptionProvider =
    FutureProvider.autoDispose<CurrentSubscription>(
      (ref) => ref.read(billingApiProvider).subscription(),
    );

/// What a purchase step answered: a value or the refusal to show.
typedef Attempt<T> = ({T? value, ApiFailure? failure});

@immutable
class PurchaseState {
  const PurchaseState({this.quoting, this.creating = false});

  /// The code of the package whose quote is being read.
  final String? quoting;

  /// An order is being created.
  final bool creating;

  bool get busy => quoting != null || creating;
}

final purchaseControllerProvider =
    NotifierProvider.autoDispose<PurchaseController, PurchaseState>(
      PurchaseController.new,
    );

/// SCR-30 buying (UC-37, UC-38): the backend's quote of a package, then a
/// PENDING order and the checkout of its gateway. One step at a time.
class PurchaseController extends Notifier<PurchaseState> {
  @override
  PurchaseState build() => const PurchaseState();

  BillingApi get _api => ref.read(billingApiProvider);

  Future<Attempt<OrderQuote>> quote(String packageCode) async {
    if (state.busy) return (value: null, failure: null);
    state = PurchaseState(quoting: packageCode);
    try {
      final quote = await _api.quote(packageCode);
      return (value: quote, failure: null);
    } on ApiFailure catch (failure) {
      return (value: null, failure: failure);
    } finally {
      if (ref.mounted) state = const PurchaseState();
    }
  }

  Future<Attempt<CreatedOrder>> createOrder(
    String packageCode,
    GatewayCode gateway,
  ) async {
    if (state.busy) return (value: null, failure: null);
    state = const PurchaseState(creating: true);
    try {
      final created = await _api.createOrder(packageCode, gateway);
      return (value: created, failure: null);
    } on ApiFailure catch (failure) {
      return (value: null, failure: failure);
    } finally {
      if (ref.mounted) state = const PurchaseState();
    }
  }
}

@immutable
class PaymentResultState {
  const PaymentResultState({this.order, this.failure, this.timedOut = false});

  /// Null until the order is read.
  final SubscriptionOrder? order;

  /// The order could not be read (or cancelled); shown with a retry.
  final ApiFailure? failure;

  /// The order is still PENDING after [PaymentResultController.limit].
  final bool timedOut;
}

final paymentResultControllerProvider = NotifierProvider.autoDispose
    .family<PaymentResultController, PaymentResultState, PaymentReturn>(
      PaymentResultController.new,
    );

/// SCR-31 Payment Result (SRS 3.10.2, UC-39, BR-53): the address the
/// gateway sent the Trader back to only names the order; the result is the
/// order's status as the backend reports it. A PENDING order is read every
/// [every] for at most [limit] (MSG37), then "check again" starts another
/// round. SePay's `cancelled` asks the backend to cancel the order at the
/// gateway once (DS-04b), so the Trader may order again at once; `cancelled`
/// and `error` are not polled, as on the web.
class PaymentResultController extends Notifier<PaymentResultState> {
  PaymentResultController(this.back);

  final PaymentReturn back;

  static const every = Duration(seconds: 5);
  static const limit = Duration(minutes: 2);

  Timer? _poll;
  Timer? _limit;
  bool _cancelAsked = false;
  bool _reading = false;

  @override
  PaymentResultState build() {
    ref.onDispose(_stop);
    ref.loadAfterBuild(load);
    return const PaymentResultState();
  }

  BillingApi get _api => ref.read(billingApiProvider);

  bool get _polls => back.result == null;

  /// Reads the order (or, once, cancels it), then polls while PENDING.
  Future<void> load() async {
    if (_reading) return;
    _reading = true;
    try {
      final cancel = back.result == GatewayResult.cancelled && !_cancelAsked;
      final order = cancel
          ? await _api.cancelOrder(back.orderCode)
          : await _api.order(back.orderCode);
      if (cancel) _cancelAsked = true;
      if (!ref.mounted) return;
      _settle(order);
    } on ApiFailure catch (failure) {
      if (!ref.mounted) return;
      _stop();
      state = PaymentResultState(order: state.order, failure: failure);
    } finally {
      _reading = false;
    }
  }

  /// Another round of [limit] after the first one ran out.
  void checkAgain() {
    state = PaymentResultState(order: state.order);
    unawaited(load());
  }

  void _settle(SubscriptionOrder order) {
    state = PaymentResultState(order: order, timedOut: state.timedOut);
    if (order.status.settled) {
      _stop();
      if (order.status == OrderStatus.paid) {
        ref.invalidate(currentSubscriptionProvider);
      }
      return;
    }
    if (!_polls || _poll != null) return;
    _poll = ref.pollEvery(every, () => unawaited(load()));
    _limit = Timer(limit, () {
      _stop();
      if (ref.mounted) {
        state = PaymentResultState(order: state.order, timedOut: true);
      }
    });
  }

  void _stop() {
    _poll?.cancel();
    _poll = null;
    _limit?.cancel();
    _limit = null;
  }
}

@immutable
class PaymentHistoryState {
  const PaymentHistoryState({
    this.items,
    this.page = 0,
    this.total = 0,
    this.failure,
    this.loadingMore = false,
    this.moreFailure,
  });

  /// Null until the first page arrives.
  final List<SubscriptionOrder>? items;
  final int page;
  final int total;
  final ApiFailure? failure;
  final bool loadingMore;
  final ApiFailure? moreFailure;

  bool get hasMore => items != null && items!.length < total;

  PaymentHistoryState copyWith({
    List<SubscriptionOrder>? items,
    int? page,
    int? total,
    ApiFailure? failure,
    bool clearFailure = false,
    bool? loadingMore,
    ApiFailure? moreFailure,
    bool clearMoreFailure = false,
  }) => PaymentHistoryState(
    items: items ?? this.items,
    page: page ?? this.page,
    total: total ?? this.total,
    failure: clearFailure ? null : failure ?? this.failure,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailure: clearMoreFailure ? null : moreFailure ?? this.moreFailure,
  );
}

final paymentHistoryControllerProvider =
    NotifierProvider.autoDispose<PaymentHistoryController, PaymentHistoryState>(
      PaymentHistoryController.new,
    );

/// SCR-32 Payment History (SRS 3.10.2, UC-39): the Trader's PAID and FAILED
/// orders newest first, 20 a page as the web, the next page read as the list
/// nears its end.
class PaymentHistoryController extends Notifier<PaymentHistoryState> {
  static const pageSize = 20;

  @override
  PaymentHistoryState build() {
    ref.loadAfterBuild(load);
    return const PaymentHistoryState();
  }

  BillingApi get _api => ref.read(billingApiProvider);

  Future<void> load() async {
    state = state.copyWith(clearFailure: true, clearMoreFailure: true);
    try {
      final page = await _api.orders(pageSize: pageSize);
      if (!ref.mounted) return;
      state = PaymentHistoryState(
        items: page.items,
        page: 1,
        total: page.total,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted) return;
      state = PaymentHistoryState(failure: failure);
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || state.moreFailure != null) {
      return;
    }
    state = state.copyWith(loadingMore: true);
    try {
      final page = await _api.orders(page: state.page + 1, pageSize: pageSize);
      if (!ref.mounted) return;
      // A new order shifts the pages: one already shown is not repeated.
      final shown = {for (final order in state.items!) order.orderCode};
      state = state.copyWith(
        items: [
          ...state.items!,
          for (final order in page.items)
            if (!shown.contains(order.orderCode)) order,
        ],
        page: page.page,
        total: page.total,
        loadingMore: false,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(loadingMore: false, moreFailure: failure);
    }
  }

  void retryMore() {
    state = state.copyWith(clearMoreFailure: true);
    unawaited(loadMore());
  }
}
