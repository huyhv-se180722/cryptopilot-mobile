import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/cp_tag.dart';
import '../application/billing_controllers.dart';
import '../domain/billing.dart';
import 'billing_format.dart';

/// What the confirmation ended with.
sealed class CheckoutOutcome {
  const CheckoutOutcome();
}

/// An order was created: its gateway page opens next.
class CheckoutStarted extends CheckoutOutcome {
  const CheckoutStarted(this.created);

  final CreatedOrder created;
}

/// The backend refused a second order (MSG61): the one waiting opens.
class CheckoutPendingOrder extends CheckoutOutcome {
  const CheckoutPendingOrder(this.orderCode);

  final String orderCode;
}

/// SCR-30 confirmation: an order summary from the backend quote (price,
/// type, period, value carried over, bonus days, BR-55/BR-63); paying
/// creates the order. The gateway is the administrator's concern, so a
/// choice shows only when more than one is on (as the web).
class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({required this.package, required this.quote, super.key});

  final SubscriptionPackage package;
  final OrderQuote quote;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  GatewayCode? _gateway;
  ApiFailure? _failure;

  Future<void> _pay(GatewayCode gateway) async {
    setState(() => _failure = null);
    final attempt = await ref
        .read(purchaseControllerProvider.notifier)
        .createOrder(widget.quote.packageCode, gateway);
    if (!mounted) return;
    if (attempt.value case final created?) {
      Navigator.of(context).pop(CheckoutStarted(created));
    } else if (attempt.failure case final failure?) {
      setState(() => _failure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final quote = widget.quote;
    final gateways = ref.watch(billingGatewaysProvider);
    final enabled = [
      for (final g in gateways.value ?? const <PaymentGateway>[])
        if (g.enabled) g.code,
    ];
    final chosen = _gateway != null && enabled.contains(_gateway)
        ? _gateway
        : enabled.firstOrNull;
    final creating = ref.watch(purchaseControllerProvider).creating;
    final days = quote.endAt.difference(quote.startAt).inHours ~/ 24;
    // Only an upgrade turns the unused value into money off; a renewal
    // keeps it as days.
    final carried =
        quote.orderType == OrderType.upgrade &&
        (num.tryParse(quote.carriedValueVnd) ?? 0) > 0;
    final pending = _failure == null ? null : pendingOrderOf(_failure!);

    Widget line(String name, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(name, style: text.bodySmall?.copyWith(color: cp.muted)),
          ),
          const SizedBox(width: 12),
          Flexible(child: value),
        ],
      ),
    );

    return SingleChildScrollView(
      key: const Key('billing-checkout'),
      padding: const EdgeInsets.fromLTRB(CpSpace.page, 0, CpSpace.page, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.billingQuoteTitle(widget.package.name),
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cp.raised,
              borderRadius: BorderRadius.circular(CpRadius.group),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.package.name,
                        style: text.bodySmall?.copyWith(color: cp.muted),
                      ),
                    ),
                    CpTag(
                      orderTypeName(l, quote.orderType),
                      color: cp.primary,
                      textKey: const Key('billing-quote-type'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  vnd(quote.amount),
                  key: const Key('billing-quote-amount'),
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          line(
            l.billingPeriod,
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l.billingPeriodValue(
                    billingDay(quote.startAt),
                    billingDay(quote.endAt),
                  ),
                  textAlign: TextAlign.end,
                  style: text.bodySmall,
                ),
                Text(
                  l.billingPeriodDays('$days'),
                  style: text.bodySmall?.copyWith(color: cp.muted),
                ),
              ],
            ),
          ),
          if (carried)
            line(
              l.billingCarriedValue,
              Text(
                vnd(quote.carriedValueVnd),
                key: const Key('billing-quote-carried'),
                textAlign: TextAlign.end,
                style: text.bodySmall,
              ),
            ),
          if (quote.bonusDays > 0)
            line(
              l.billingBonusDays,
              Text(
                l.billingBonusValue('${quote.bonusDays}'),
                key: const Key('billing-quote-bonus'),
                textAlign: TextAlign.end,
                style: text.bodySmall?.copyWith(color: cp.positive),
              ),
            ),
          if (gateways.isLoading && !gateways.hasValue)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (enabled.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                l.billingNoGateway,
                key: const Key('billing-no-gateway'),
                style: text.bodySmall?.copyWith(color: cp.warning),
              ),
            )
          else if (enabled.length > 1) ...[
            const SizedBox(height: 12),
            Text(
              l.billingPayWith,
              style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            RadioGroup<GatewayCode>(
              groupValue: chosen,
              onChanged: (value) {
                if (!creating && value != null) {
                  setState(() => _gateway = value);
                }
              },
              child: Column(
                children: [
                  for (final code in enabled)
                    RadioListTile<GatewayCode>(
                      key: Key('billing-gateway-${code.wire}'),
                      contentPadding: EdgeInsets.zero,
                      value: code,
                      title: Text(gatewayName(l, code)),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline, size: 14, color: cp.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.billingQuoteNote,
                  style: text.bodySmall?.copyWith(color: cp.muted),
                ),
              ),
            ],
          ),
          if (_failure case final failure?) ...[
            const SizedBox(height: 8),
            Text(
              billingFailureText(l, failure),
              key: const Key('billing-checkout-error'),
              style: text.bodySmall?.copyWith(color: cp.negative),
            ),
            if (pending != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const Key('billing-open-pending'),
                  onPressed: () =>
                      Navigator.of(context).pop(CheckoutPendingOrder(pending)),
                  child: Text(l.billingOpenPending),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: creating
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: Text(l.billingCancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: const Key('billing-pay'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: creating || chosen == null
                      ? null
                      : () => unawaited(_pay(chosen)),
                  child: Text(
                    creating
                        ? l.billingRedirecting
                        : l.billingPay(vnd(quote.amount)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
