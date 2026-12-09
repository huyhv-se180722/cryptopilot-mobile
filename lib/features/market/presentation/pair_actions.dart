import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/widgets/sign_in_prompt.dart';
import '../domain/candle.dart';
import '../domain/market.dart';

/// What other features offer on a pair (the watchlist's toggle, the alerts'
/// "Alert"), shown in the bottom bar of the analysis screen; composed in
/// `main.dart` so the features do not depend on each other.
typedef PairActionsBuilder =
    Widget Function(BuildContext context, MarketPair pair);

final pairActionsProvider = Provider<PairActionsBuilder?>((ref) => null);

/// Ask AI about a pair at the timeframe on screen (SRS 3.9.1: "Ask AI" on
/// SCR-10 and SCR-11); composed in `main.dart`, absent when not offered.
typedef AskAiOnPair =
    void Function(BuildContext context, MarketPair pair, Timeframe timeframe);

final askAiOnPairProvider = Provider<AskAiOnPair?>((ref) => null);

/// Opens the Trade tab on a pair, in its market (RF-33: "Manage on the
/// trading screen" of a plan held on the demo account); composed in
/// `main.dart`, so a plan never imports paper trading
/// (cp-paper-trading-boundary). Absent when not offered.
typedef OpenTradeOnPair =
    void Function(BuildContext context, WidgetRef ref, MarketPair pair);

final openTradeOnPairProvider = Provider<OpenTradeOnPair?>((ref) => null);

/// The location of a pair's analysis screen (SCR-10 Spot, SCR-11 Futures).
String analysisLocation(Market market, String symbol) =>
    '/analysis/${market.path}/$symbol';

/// SRS 3.3.2 / 3.3.3: selecting a pair on SCR-09, SCR-12 or SCR-08 opens its
/// analysis. The analysis is a Trader's (SRS 3.1.3): a guest reading the
/// markets (T-161) is asked to sign in instead.
void openPairAnalysis(BuildContext context, MarketPair pair) {
  if (ProviderScope.containerOf(context, listen: false).read(isGuestProvider)) {
    unawaited(SignInPrompt.show(context));
    return;
  }
  unawaited(context.push(analysisLocation(pair.market, pair.symbol)));
}
