import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/json/json_read.dart';
import '../../../core/realtime/realtime_hub.dart';
import '../../../core/realtime/reload_on_reconnect.dart';
import '../../../core/state/load_after_build.dart';
import '../../market/data/market_api.dart';
import '../../market/domain/candle.dart';
import '../../market/domain/market.dart';
import '../../market/domain/order_book.dart';
import 'candle_cache.dart';

typedef CandleKey = ({Market market, String symbol, ChartTimeframe tf});

/// How the last state differs from the one before, so the chart page gets
/// one `update` per kline instead of the whole list again.
enum CandleChange { reset, update, prepend }

@immutable
class CandlesState {
  const CandlesState({
    this.candles,
    this.fromCache = false,
    this.failure,
    this.change = CandleChange.reset,
    this.prepended = 0,
    this.loadingOlder = false,
    this.olderDone = false,
  });

  /// Oldest first; the last one may be forming ([Candle.closed] false).
  final List<Candle>? candles;

  /// Drawn from the device while the fresh ones load.
  final bool fromCache;
  final ApiFailure? failure;
  final CandleChange change;

  /// Candles put in front by the last [CandleChange.prepend].
  final int prepended;
  final bool loadingOlder;
  final bool olderDone;

  CandlesState copyWith({
    List<Candle>? candles,
    bool? fromCache,
    ApiFailure? failure,
    bool clearFailure = false,
    CandleChange? change,
    int? prepended,
    bool? loadingOlder,
    bool? olderDone,
  }) => CandlesState(
    candles: candles ?? this.candles,
    fromCache: fromCache ?? this.fromCache,
    failure: clearFailure ? null : failure ?? this.failure,
    change: change ?? this.change,
    prepended: prepended ?? this.prepended,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    olderDone: olderDone ?? this.olderDone,
  );
}

final candleRepositoryProvider = NotifierProvider.autoDispose
    .family<CandleRepository, CandlesState, CandleKey>(CandleRepository.new);

/// One source of truth for the candles of a pair and timeframe (ADR-012 /
/// D-144, D-150), for every chart that shows them: the cached ones at once,
/// the fresh 500 closed ones read at the same time (SRS 3.3.2), the forming
/// one from `/topic/kline.{M}.{S}.{tf}`, older ones on demand. Subscribed
/// while a chart listens, unsubscribed with the last one. Candles that closed
/// while the socket was away are read again on the next connection and
/// joined to the older ones already drawn, so the chart never has a hole
/// (T-138).
///
/// A timeframe the backend does not store (TR-35, T-166) has no kline
/// topic: its candles come from `chart-candles`, the forming one built from
/// `/topic/trades.{M}.{S}` (folded at most every [tradeRepaint]), and the
/// page is read again every [pageRefresh] to correct what the trades built,
/// as the web does. Nothing of it is kept on the device.
class CandleRepository extends Notifier<CandlesState> {
  CandleRepository(this.key);

  /// The page size when the Trader reaches the left edge.
  static const olderPage = 300;

  /// How often trades are folded into the chart of an unstored timeframe.
  static const tradeRepaint = Duration(milliseconds: 250);

  /// How often the page of an unstored timeframe is read again.
  static const pageRefresh = Duration(minutes: 1);

  final CandleKey key;

  bool _catchingUp = false;
  final List<({String price, String quantity, DateTime time})> _pending = [];
  Timer? _flush;

  MarketApi get _api => ref.read(marketApiProvider);
  CandleCache get _cache => ref.read(candleCacheProvider);

  /// The stored timeframe, or null for one read from the exchange.
  Timeframe? get _stored => key.tf.stored;

  @override
  CandlesState build() {
    final hub = ref.read(realtimeHubProvider.notifier);
    final suffix = '${key.market.wire}.${key.symbol}';
    final stored = _stored;
    final StreamSubscription<Object?> live;
    Timer? refresh;
    if (stored != null) {
      live = hub.watch('/topic/kline.$suffix.${stored.wire}').listen(_onKline);
    } else {
      live = hub.watch('/topic/trades.$suffix').listen(_onTrades);
      refresh = Timer.periodic(pageRefresh, (_) => unawaited(_catchUp()));
    }
    ref
      ..onDispose(() {
        _flush?.cancel();
        refresh?.cancel();
        unawaited(live.cancel());
      })
      ..reloadOnReconnect(() => unawaited(_catchUp()));
    ref.loadAfterBuild(load);
    return const CandlesState();
  }

  /// The latest page: closed candles of a stored timeframe, or the
  /// exchange's with the forming one last.
  Future<List<Candle>> _latest() {
    final stored = _stored;
    return stored != null
        ? _api.candles(key.market, key.symbol, stored)
        : _api.chartCandles(key.market, key.symbol, key.tf);
  }

  Future<void> load() async {
    // A provider read with no listener is gone before its first load.
    if (!ref.mounted) return;
    final stored = _stored;
    final cached = stored == null
        ? Future<List<Candle>?>.value()
        : _cache.read(key.market, key.symbol, stored);
    final fresh = _latest();
    // Whichever comes first draws; the cache never replaces fresh candles.
    unawaited(
      cached.then((list) {
        if (!ref.mounted || list == null || list.isEmpty) return;
        if (state.candles != null && !state.fromCache) return;
        state = state.copyWith(
          candles: list,
          fromCache: true,
          change: CandleChange.reset,
        );
      }),
    );
    try {
      final list = await fresh;
      if (!ref.mounted) return;
      state = state.copyWith(
        candles: _withForming(list),
        fromCache: false,
        clearFailure: true,
        change: CandleChange.reset,
        olderDone: false,
      );
      _keep(list);
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(failure: failure);
    }
  }

  /// Only the stored timeframes are kept on the device.
  void _keep(List<Candle> list) {
    final stored = _stored;
    if (stored != null) {
      unawaited(_cache.write(key.market, key.symbol, stored, list));
    }
  }

  /// The latest closed candles again, after pushes may have been missed:
  /// they replace the drawn ones they overlap; older ones already drawn stay
  /// when they touch them, and are dropped when a hole would part them.
  Future<void> _catchUp() async {
    if (!ref.mounted || _catchingUp) return;
    final drawn = state.candles;
    if (drawn == null || drawn.isEmpty || state.fromCache) return load();
    _catchingUp = true;
    try {
      final fresh = await _latest();
      if (!ref.mounted || fresh.isEmpty) return;
      final now = state.candles ?? drawn;
      final first = fresh.first.openTime;
      final older = [
        for (final c in now)
          if (c.openTime.isBefore(first)) c,
      ];
      final joined =
          older.isEmpty ||
          !key.tf.nextOpen(older.last.openTime).isBefore(first);
      final forming = now.last;
      state = state.copyWith(
        candles: [
          if (joined) ...older,
          ...fresh,
          if (!forming.closed && forming.openTime.isAfter(fresh.last.openTime))
            forming,
        ],
        clearFailure: true,
        change: CandleChange.reset,
        olderDone: joined && state.olderDone,
      );
      _keep(fresh);
    } on ApiFailure {
      // What is drawn stays; the next connection tries again.
    } finally {
      _catchingUp = false;
    }
  }

  /// Keeps a forming candle that arrived before the REST answer.
  List<Candle> _withForming(List<Candle> closed) {
    final last = state.candles?.lastOrNull;
    if (last == null || last.closed || state.fromCache) return closed;
    if (closed.isNotEmpty && !last.openTime.isAfter(closed.last.openTime)) {
      return closed;
    }
    return [...closed, last];
  }

  void _onKline(Object? body) {
    final Candle candle;
    try {
      candle = decodeCandle(body);
    } on DecodeException {
      return;
    }
    final list = state.candles;
    if (list == null || list.isEmpty || state.fromCache) return;
    final last = list.last;
    if (candle.openTime == last.openTime) {
      state = state.copyWith(
        candles: [...list.sublist(0, list.length - 1), candle],
        change: CandleChange.update,
      );
    } else if (candle.openTime.isAfter(key.tf.nextOpen(last.openTime))) {
      // Candles are missing in between: read them before drawing this one.
      unawaited(_catchUp());
    } else if (candle.openTime.isAfter(last.openTime)) {
      state = state.copyWith(
        candles: [...list, candle],
        change: CandleChange.update,
      );
    }
  }

  void _onTrades(Object? body) {
    final List<MarketTrade> trades;
    try {
      trades = decodeMarketTrades(body);
    } on DecodeException {
      return;
    }
    _pending.addAll([
      for (final t in trades)
        (price: t.price, quantity: t.quantity, time: t.time),
    ]);
    _flush ??= Timer(tradeRepaint, _fold);
  }

  /// The trades since the last repaint folded in: one update per changed
  /// candle, so a candle that closed is drawn whole before the next opens.
  void _fold() {
    _flush = null;
    if (!ref.mounted) return;
    final trades = List.of(_pending);
    _pending.clear();
    final list = state.candles;
    if (list == null || list.isEmpty || state.fromCache) return;
    final folded = foldTrades(list, trades, key.tf);
    if (identical(folded, list)) return;
    final opened = folded.length - list.length;
    if (opened > 0) {
      // The candle that was forming, closed with its last trades.
      final closing = folded[list.length - 1];
      state = state.copyWith(
        candles: [...list.sublist(0, list.length - 1), closing],
        change: CandleChange.update,
      );
      if (opened > 1) {
        state = state.copyWith(candles: folded, change: CandleChange.reset);
        return;
      }
    }
    state = state.copyWith(candles: folded, change: CandleChange.update);
  }

  /// Older closed candles in front of the first one (the left edge).
  Future<void> loadOlder() async {
    final list = state.candles;
    if (list == null ||
        list.isEmpty ||
        state.fromCache ||
        state.loadingOlder ||
        state.olderDone) {
      return;
    }
    state = state.copyWith(loadingOlder: true);
    try {
      final first = list.first.openTime;
      final stored = _stored;
      final page = stored != null
          ? await _api.candles(
              key.market,
              key.symbol,
              stored,
              limit: olderPage,
              to: first,
            )
          : await _api.chartCandles(
              key.market,
              key.symbol,
              key.tf,
              limit: olderPage,
              to: first,
              forming: false,
            );
      final older = [
        for (final c in page)
          if (c.openTime.isBefore(first)) c,
      ];
      if (!ref.mounted) return;
      final now = state.candles ?? list;
      state = state.copyWith(
        candles: [...older, ...now],
        change: older.isEmpty ? state.change : CandleChange.prepend,
        prepended: older.length,
        loadingOlder: false,
        olderDone: older.isEmpty,
      );
    } on ApiFailure {
      if (ref.mounted) state = state.copyWith(loadingOlder: false);
    }
  }
}
