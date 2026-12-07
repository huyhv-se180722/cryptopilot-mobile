import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/brand_surfaces.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../../core/widgets/cp_tag.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/billing_controllers.dart';
import '../domain/billing.dart';
import 'billing_format.dart';
import 'billing_routes.dart';
import 'checkout_sheet.dart';

enum _Period { monthly, yearly }

/// SCR-30 Subscription Plans (SRS 3.10.1, UC-37/38, Table 3.1): the plan
/// held, the packages of one billing period with their rights, and buying
/// one through the backend's quote and a payment gateway. A lower tier than
/// the plan held cannot be bought (the backend refuses it too). The plan
/// changes only once the gateway confirms the payment (BR-53).
class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  _Period _period = _Period.monthly;

  Future<void> _refresh() async {
    ref
      ..invalidate(billingPackagesProvider)
      ..invalidate(currentSubscriptionProvider)
      ..invalidate(billingGatewaysProvider);
    await Future.wait([
      ref.read(billingPackagesProvider.future),
      ref.read(currentSubscriptionProvider.future),
    ]).catchError((Object _) => const <Object>[]);
  }

  Future<void> _buy(SubscriptionPackage package) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final attempt = await ref
        .read(purchaseControllerProvider.notifier)
        .quote(package.code);
    if (!mounted) return;
    if (attempt.failure case final failure?) {
      messenger.showSnackBar(
        SnackBar(content: Text(billingFailureText(l, failure))),
      );
      return;
    }
    final quote = attempt.value;
    if (quote == null) return;
    final next = await showModalBottomSheet<CheckoutOutcome>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => CheckoutSheet(package: package, quote: quote),
    );
    if (!mounted || next == null) return;
    switch (next) {
      case CheckoutStarted(:final created):
        unawaited(context.push(BillingRoutes.payment, extra: created));
      case CheckoutPendingOrder(:final orderCode):
        unawaited(context.push(BillingRoutes.resultOf(orderCode)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final packages = ref.watch(billingPackagesProvider);
    final current = ref.watch(currentSubscriptionProvider);
    final purchase = ref.watch(purchaseControllerProvider);
    // Read early so the confirmation has them when it opens.
    ref.watch(billingGatewaysProvider);
    final held = current.value?.tier ?? PlanTier.free;

    final failure = packages.error ?? current.error;
    final List<Widget> body;
    if (failure != null && (!packages.hasValue || !current.hasValue)) {
      body = [
        _Failure(
          key: const Key('billing-failure'),
          failure: failure,
          onRetry: _refresh,
        ),
      ];
    } else if (!packages.hasValue || !current.hasValue) {
      body = [
        for (var i = 0; i < 3; i++)
          Container(
            key: i == 0 ? const Key('billing-loading') : null,
            height: 180,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cp.raised,
              borderRadius: BorderRadius.circular(CpRadius.card),
            ),
          ),
      ];
    } else {
      final shown = [
        for (final p in packages.requireValue)
          if (p.tier == PlanTier.free ||
              (_period == _Period.yearly
                  ? p.durationDays == yearDays
                  : p.durationDays != yearDays))
            p,
      ];
      body = shown.isEmpty
          ? [
              EmptyState(
                key: const Key('billing-empty'),
                icon: Icons.workspace_premium_outlined,
                message: l.billingNoPackages,
              ),
            ]
          : [
              for (final p in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PackageCard(
                    package: p,
                    held: held,
                    busy: purchase.busy,
                    quoting: purchase.quoting == p.code,
                    onBuy: () => unawaited(_buy(p)),
                  ),
                ),
            ];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.billingTitle),
        actions: [
          IconButton(
            key: const Key('billing-open-history'),
            tooltip: l.billingViewHistory,
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => unawaited(context.push(BillingRoutes.history)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          key: const Key('billing-plans'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(CpSpace.page, 4, CpSpace.page, 24),
          children: [
            Text(
              l.billingSubtitle,
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
            const SizedBox(height: 12),
            if (current.value case final sub?) ...[
              _CurrentPlan(subscription: sub),
              const SizedBox(height: 12),
            ],
            Semantics(
              label: l.billingPeriodLabel,
              child: SegmentedButton<_Period>(
                key: const Key('billing-period'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _Period.monthly,
                    label: Text(l.billingMonthly),
                  ),
                  ButtonSegment(
                    value: _Period.yearly,
                    label: Text(l.billingYearly),
                  ),
                ],
                selected: {_period},
                onSelectionChanged: (value) =>
                    setState(() => _period = value.first),
              ),
            ),
            const SizedBox(height: 12),
            ...body,
          ],
        ),
      ),
    );
  }
}

class _CurrentPlan extends StatelessWidget {
  const _CurrentPlan({required this.subscription});

  final CurrentSubscription subscription;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final sub = subscription;
    final end = sub.endAt;
    final bonus = sub.bonusDays ?? 0;
    return Container(
      key: const Key('billing-current'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cp.surface,
        border: Border.all(color: cp.border),
        borderRadius: BorderRadius.circular(CpRadius.group),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.billingCurrentTitle,
            style: text.labelSmall?.copyWith(color: cp.muted),
          ),
          const SizedBox(height: 2),
          Text(
            sub.tier == PlanTier.free || end == null
                ? l.billingCurrentFree
                : l.billingCurrentPaid(
                    sub.packageName ?? sub.tier.wire,
                    billingDay(end),
                  ),
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (bonus > 0) ...[
            const SizedBox(height: 2),
            Text(
              l.billingCurrentBonus('$bonus'),
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// One package: price and period, limits, rights and the button its tier
/// allows for the plan held.
class PackageCard extends StatelessWidget {
  const PackageCard({
    required this.package,
    required this.held,
    required this.busy,
    required this.quoting,
    required this.onBuy,
    super.key,
  });

  final SubscriptionPackage package;
  final PlanTier held;
  final bool busy;
  final bool quoting;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final p = package;
    final action = packageAction(p, held);
    String limit(int? value) => value == null ? l.billingUnlimited : '$value';
    final features = <(String, bool)>[
      (l.billingFeatureFuturesAnalysis, p.futuresAnalysis),
      (l.billingFeatureScoreComponents, p.scoreComponents),
      (l.billingFeatureIndicatorAlert, p.indicatorAlert),
      (l.billingFeatureExternalAlertChannels, p.externalAlertChannels),
      (l.billingFeatureAdvancedPerformance, p.advancedPerformance),
      // No row for newsAiInsight: the news summaries are open to every plan.
      (l.billingFeatureAiPerformanceContext, p.aiPerformanceContext),
      (l.billingFeatureVideoPost, p.videoPost),
    ];
    final highlighted = p.tier == held;
    final days = p.durationDays;

    Widget row(String name, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(name, style: text.bodySmall?.copyWith(color: cp.muted)),
          ),
          Text(value, style: text.bodySmall),
        ],
      ),
    );

    // v4 (D-168): Premium carries the brand gradient outline; the plan held
    // a blue one; the others a hairline.
    final premium = p.tier == PlanTier.premium;
    final card = Container(
      key: Key('billing-package-${p.code}'),
      padding: const EdgeInsets.all(CpSpace.lg),
      decoration: premium
          ? null
          : BoxDecoration(
              border: Border.all(
                color: highlighted ? cp.primary : cp.border,
                width: highlighted ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(CpRadius.card),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.name,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (highlighted) CpTag(l.billingCurrentBadge, color: cp.primary),
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: p.tier == PlanTier.free
                      ? l.billingFreePrice
                      : vnd(p.price),
                  style: CpText.numbers(
                    text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (days != null)
                  TextSpan(
                    text: ' ${l.billingPerDays('$days')}',
                    style: text.bodySmall?.copyWith(color: cp.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          row(l.billingLimitPlans, limit(p.activePlanMax)),
          row(l.billingLimitWatchlist, limit(p.watchlistMax)),
          row(l.billingLimitAlerts, limit(p.activeAlertMax)),
          row(l.billingAiQuota, '${p.aiDailyQuota}'),
          const SizedBox(height: 8),
          for (final (name, on) in features)
            Semantics(
              label: '$name: ${on ? l.billingIncluded : l.billingNotIncluded}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      on ? Icons.check : Icons.remove,
                      size: 16,
                      color: on ? cp.positive : cp.muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        style: text.bodySmall?.copyWith(
                          color: on ? cp.text : cp.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          switch (action) {
            PackageAction.choose ||
            PackageAction.renew ||
            PackageAction.upgrade => FilledButton(
              key: Key('billing-buy-${p.code}'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: busy ? null : onBuy,
              child: quoting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(switch (action) {
                      PackageAction.renew => l.billingRenew,
                      PackageAction.upgrade => l.billingUpgrade,
                      _ => l.billingChoose,
                    }),
            ),
            PackageAction.lower => _Note(l.billingLowerTier),
            PackageAction.none when p.tier != PlanTier.free => _Note(
              l.billingNotForSale,
            ),
            _ => const SizedBox.shrink(),
          },
        ],
      ),
    );
    return premium ? GradientBorder(child: card) : card;
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.cp.muted),
  );
}

class _Failure extends StatelessWidget {
  const _Failure({required this.failure, required this.onRetry, super.key});

  final Object failure;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reason = switch (failure) {
      final ApiFailure failure => billingFailureText(l, failure),
      _ => l.msg43(l.errorUnknownReference),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(reason, style: TextStyle(color: context.cp.muted)),
        TextButton(
          onPressed: () => unawaited(onRetry()),
          child: Text(l.commonRetry),
        ),
      ],
    );
  }
}
