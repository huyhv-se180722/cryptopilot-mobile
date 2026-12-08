import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/cp_tag.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/billing_controllers.dart';
import '../domain/billing.dart';
import 'billing_format.dart';
import 'billing_routes.dart';

/// SCR-32 Payment History (SRS 3.10.2, UC-39): the Trader's orders newest
/// first with package, type, amount, gateway, status, created and paid time.
/// The backend lists PAID and FAILED orders only; a PENDING one is read on
/// SCR-31.
class PaymentHistoryScreen extends ConsumerWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(paymentHistoryControllerProvider);
    final controller = ref.read(paymentHistoryControllerProvider.notifier);
    final items = state.items;

    final Widget body;
    if (items == null && state.failure != null) {
      body = ListView(
        key: const Key('billing-history-failure'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            billingFailureText(l, state.failure!),
            style: TextStyle(color: cp.muted),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => unawaited(controller.load()),
              child: Text(l.commonRetry),
            ),
          ),
        ],
      );
    } else if (items == null) {
      body = ListView(
        key: const Key('billing-history-loading'),
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              height: 88,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: cp.raised,
                borderRadius: BorderRadius.circular(CpRadius.group),
              ),
            ),
        ],
      );
    } else if (items.isEmpty) {
      body = ListView(
        key: const Key('billing-history-empty'),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyState(
            icon: Icons.receipt_long_outlined,
            message: l.billingHistoryEmpty,
          ),
        ],
      );
    } else {
      body = NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 400) {
            unawaited(controller.loadMore());
          }
          return false;
        },
        child: ListView.builder(
          key: const Key('billing-history-list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(CpSpace.page, 0, CpSpace.page, 24),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index < items.length) return OrderCard(order: items[index]);
            if (state.moreFailure case final failure?) {
              return Column(
                key: const Key('billing-history-more-failure'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    billingFailureText(l, failure),
                    style: TextStyle(color: cp.negative),
                  ),
                  TextButton(
                    onPressed: controller.retryMore,
                    child: Text(l.commonRetry),
                  ),
                ],
              );
            }
            if (state.hasMore) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.billingHistoryTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CpSpace.page,
              4,
              CpSpace.page,
              8,
            ),
            child: Text(
              l.billingHistorySubtitle,
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
          ),
          Expanded(
            child: RefreshIndicator(onRefresh: controller.load, child: body),
          ),
        ],
      ),
    );
  }
}

/// One order of SCR-32; a PENDING one opens SCR-31.
class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, super.key});

  final SubscriptionOrder order;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final o = order;
    final paidAt = o.paidAt;
    final card = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  o.packageName,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              CpTag(
                orderStatusName(l, o.status),
                color: orderStatusColor(context, o.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  vnd(o.amount),
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                orderTypeName(l, o.orderType),
                style: text.bodySmall?.copyWith(color: cp.muted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${gatewayName(l, o.gateway)} · ${o.orderCode}',
            style: text.bodySmall?.copyWith(color: cp.muted),
          ),
          Text(
            [
              l.billingCreatedAt(billingTime(o.createdAt)),
              if (paidAt != null) l.billingPaidAt(billingTime(paidAt)),
            ].join(' · '),
            style: text.bodySmall?.copyWith(color: cp.muted),
          ),
        ],
      ),
    );
    return Container(
      key: Key('billing-order-${o.orderCode}'),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cp.surface,
        border: Border.all(color: cp.border),
        borderRadius: BorderRadius.circular(CpRadius.group),
      ),
      child: o.status == OrderStatus.pending
          ? InkWell(
              borderRadius: BorderRadius.circular(CpRadius.group),
              onTap: () =>
                  unawaited(context.push(BillingRoutes.resultOf(o.orderCode))),
              child: card,
            )
          : card,
    );
  }
}
