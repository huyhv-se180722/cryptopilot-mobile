import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/web/web_links.dart';
import '../application/pnl_controllers.dart';
import 'paper_text.dart';

/// Resetting both demo wallets, Spot and Futures, to their opening funds in
/// one go (D-86 Q-T5 revised), counted once: the resets left in the paid
/// period; FREE is pointed at the plans. The server refuses, with neither
/// wallet changed, while either wallet has a working order or the Futures
/// wallet an open position, and the sheet names the wallet (as the web's
/// `ResetWalletDialog`).
class ResetSheet extends ConsumerWidget {
  const ResetSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(resetControllerProvider);
    final controller = ref.read(resetControllerProvider.notifier);
    final quota = state.quota;

    final Widget status;
    if (quota == null && state.quotaFailure != null) {
      status = Column(
        key: const Key('reset-quota-failure'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            failureText(l, state.quotaFailure!),
            style: TextStyle(color: cp.muted),
          ),
          TextButton(
            onPressed: () => unawaited(controller.loadQuota()),
            child: Text(l.commonRetry),
          ),
        ],
      );
    } else if (quota == null) {
      status = const Padding(
        key: Key('reset-quota-loading'),
        padding: EdgeInsets.all(8),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (quota.free) {
      status = Column(
        key: const Key('reset-free'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.paperResetFree, style: text.bodyMedium),
          TextButton(
            key: const Key('reset-see-plans'),
            // The plans are on the web on develop until T-160 (PR #14)
            // brings SCR-30 into the app.
            onPressed: () {
              Navigator.of(context).pop();
              unawaited(ref.read(webLinksProvider).open('/subscription'));
            },
            child: Text(l.paperResetSeePlans),
          ),
        ],
      );
    } else if (quota.noPaidPeriod) {
      status = Text(
        l.paperResetNoPeriod,
        key: const Key('reset-no-period'),
        style: text.bodyMedium,
      );
    } else if (quota.usedUp) {
      status = Text(
        l.paperResetLimit,
        key: const Key('reset-used-up'),
        style: text.bodyMedium?.copyWith(color: cp.warning),
      );
    } else {
      status = Text(
        l.paperResetLeft(quota.remaining, quota.allowed),
        key: const Key('reset-left'),
        style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      );
    }

    Future<void> submit() async {
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final done = await controller.reset();
      if (!done) return;
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.paperResetDone)));
    }

    return SingleChildScrollView(
      key: const Key('reset-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DemoBanner(),
          const SizedBox(height: 8),
          Text(
            l.paperResetTitle,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(l.paperResetIntro, style: text.bodyMedium),
          const SizedBox(height: 6),
          Text(
            l.paperResetBlocked,
            style: text.bodySmall?.copyWith(color: cp.muted),
          ),
          const SizedBox(height: 12),
          status,
          if (state.failure case final failure?) ...[
            const SizedBox(height: 8),
            Text(
              resetFailureText(l, failure),
              key: const Key('reset-error'),
              style: text.bodySmall?.copyWith(color: cp.negative),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: state.resetting
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: Text(l.commonCancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('reset-submit'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: cp.negative,
                    foregroundColor: cp.onNegative,
                  ),
                  onPressed: state.resetting || !(quota?.canReset ?? false)
                      ? null
                      : () => unawaited(submit()),
                  child: state.resetting
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.paperResetSubmit),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A refused reset in the words of its code (as the web); the first
/// argument of the open-orders refusal names the wallet.
String resetFailureText(AppLocalizations l, ApiFailure failure) {
  if (failure case ProblemFailure(:final problem)) {
    switch (problem.code) {
      case 'PAPER_RESET_OPEN_ORDERS':
        final futures =
            problem.messageArgs.isNotEmpty &&
            problem.messageArgs.first == 'FUTURES';
        return l.paperResetOpenOrders(
          futures ? l.paperResetFuturesWallet : l.paperResetSpotWallet,
        );
      case 'PAPER_RESET_OPEN_POSITIONS':
        return l.paperResetOpenPositions;
      case 'PAPER_RESET_LIMIT_REACHED':
        return l.paperResetLimit;
      case 'PLAN_FEATURE_NOT_INCLUDED':
        return l.paperResetFree;
      case 'PAPER_RESET_NO_PAID_PERIOD':
        return l.paperResetNoPeriod;
    }
  }
  return failureText(l, failure);
}
