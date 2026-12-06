import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../application/billing_controllers.dart';
import '../domain/billing.dart';
import 'billing_format.dart';
import 'billing_routes.dart';

/// SCR-31 Payment Result (SRS 3.10.2, UC-39): the order's status as the
/// backend reports it after the gateway's notification (BR-53): PAID shows
/// MSG35 with the plan and its dates, FAILED or cancelled MSG36, PENDING
/// MSG37 and asks again every 5 s for up to 2 minutes, EXPIRED says so.
/// [back] is null when the address had no order code.
class PaymentResultScreen extends ConsumerWidget {
  const PaymentResultScreen({required this.back, super.key});

  final PaymentReturn? back;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final back = this.back;
    return Scaffold(
      appBar: AppBar(title: Text(l.billingResultTitle)),
      body: back == null
          ? Padding(
              key: const Key('billing-result-missing'),
              padding: const EdgeInsets.all(16),
              child: Text(l.billingResultMissing),
            )
          : _Result(back: back),
    );
  }
}

class _Result extends ConsumerWidget {
  const _Result({required this.back});

  final PaymentReturn back;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final provider = paymentResultControllerProvider(back);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final order = state.order;

    final List<Widget> content;
    if (order == null && state.failure != null) {
      content = [
        Text(
          billingFailureText(l, state.failure!),
          key: const Key('billing-result-failure'),
          style: TextStyle(color: cp.muted),
        ),
        TextButton(
          onPressed: () => unawaited(controller.load()),
          child: Text(l.commonRetry),
        ),
      ];
    } else if (order == null) {
      content = const [
        Center(
          key: Key('billing-result-loading'),
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          ),
        ),
      ];
    } else {
      final paid = order.status == OrderStatus.paid;
      // The gateway's word only explains an order it has not settled as
      // paid (as the web).
      final leftUnpaid = back.result != null && !paid;
      final pending = order.status == OrderStatus.pending && !leftUnpaid;
      final current = paid ? ref.watch(currentSubscriptionProvider) : null;
      final sub = current?.value;

      final IconData icon;
      final Color color;
      final String title;
      final String? body;
      if (paid) {
        icon = Icons.check_circle;
        color = cp.positive;
        title = l.billingResultPaidTitle;
        final start = sub?.startAt;
        final end = sub?.endAt;
        body = order.orderType == OrderType.renew
            ? l.billingResultRenewBody(order.packageName)
            : start != null && end != null
            ? l.msg35(order.packageName, billingDay(start), billingDay(end))
            : null;
      } else if (leftUnpaid && back.result == GatewayResult.cancelled) {
        icon = Icons.cancel_outlined;
        color = cp.muted;
        title = l.billingResultCancelledTitle;
        body = l.msg36;
      } else if (leftUnpaid || order.status == OrderStatus.failed) {
        icon = Icons.cancel;
        color = cp.negative;
        title = l.billingResultFailedTitle;
        body = l.msg36;
      } else if (order.status == OrderStatus.expired) {
        icon = Icons.cancel_outlined;
        color = cp.muted;
        title = l.billingResultExpiredTitle;
        body = l.billingResultExpiredBody;
      } else {
        icon = Icons.schedule;
        color = cp.warning;
        title = state.timedOut
            ? l.billingResultSlowTitle
            : l.billingResultPendingTitle;
        body = state.timedOut
            ? l.billingResultSlowBody
            : l.msg37(gatewayName(l, order.gateway));
      }

      content = [
        Icon(icon, size: 48, color: color),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            title,
            key: const Key('billing-result-title'),
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: 8),
          Text(
            body,
            key: const Key('billing-result-body'),
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: cp.muted),
          ),
        ],
        if (pending && !state.timedOut) ...[
          const SizedBox(height: 8),
          Text(
            l.billingResultPendingNote,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: cp.muted),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          '${order.packageName} · ${vnd(order.amount)}',
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          '${l.billingResultOrder(order.orderCode)} · '
          '${gatewayName(l, order.gateway)}',
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: cp.muted),
        ),
        if (state.failure case final failure?) ...[
          const SizedBox(height: 8),
          Text(
            billingFailureText(l, failure),
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: cp.negative),
          ),
        ],
        const SizedBox(height: 20),
        if (pending && (state.timedOut || state.failure != null))
          FilledButton(
            key: const Key('billing-check-again'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: controller.checkAgain,
            child: Text(l.billingCheckAgain),
          ),
        const SizedBox(height: 8),
        if (paid || leftUnpaid)
          FilledButton(
            key: const Key('billing-back-to-plans'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => _backToPlans(context),
            child: Text(l.billingBackToPlans),
          )
        else
          OutlinedButton(
            key: const Key('billing-back-to-plans'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => _backToPlans(context),
            child: Text(l.billingBackToPlans),
          ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const Key('billing-result-history'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => context.pushReplacement(BillingRoutes.history),
          child: Text(l.billingViewHistory),
        ),
      ];
    }

    return ListView(
      key: const Key('billing-result'),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: content,
        ),
      ],
    );
  }

  /// Back to SCR-30 if it is underneath, else to it.
  void _backToPlans(BuildContext context) {
    final router = GoRouter.of(context);
    final under = router.routerDelegate.currentConfiguration.matches;
    final onPlans =
        under.length > 1 &&
        under[under.length - 2].matchedLocation == BillingRoutes.plans;
    if (onPlans && router.canPop()) {
      router.pop();
    } else {
      router.pushReplacement(BillingRoutes.plans);
    }
  }
}
