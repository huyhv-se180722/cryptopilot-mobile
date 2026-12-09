import 'dart:async';

import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/errors/api_problem.dart';
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/journal/domain/journal.dart';
import 'package:cryptopilot_mobile/features/journal/domain/manual_trade.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_form_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_detail.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_form.dart';

import 'fakes.dart';

PlanPosition positionOf({
  PositionState status = PositionState.open,
  String? unrealizedPnl = '6.150000000000',
  String? netPnl,
  CloseReason? closeReason,
  bool onDemoAccount = false,
}) => PlanPosition(
  status: status,
  fillPrice: '66800.000000000000',
  quantity: '0.015000000000',
  entryTime: now.subtract(const Duration(hours: 2)),
  entryFee: '0.501000000000',
  liquidationPrice: '60150.000000000000',
  currentPrice: '67210.000000000000',
  unrealizedPnl: status == PositionState.open ? unrealizedPnl : null,
  exitPrice: status == PositionState.closed ? '69000.000000000000' : null,
  exitTime: status == PositionState.closed ? now : null,
  closeReason: closeReason,
  realizedPnl: status == PositionState.closed ? '19.900000000000' : null,
  feeAmount: status == PositionState.closed ? '1.200000000000' : null,
  fundingFeeAmount: '-0.300000000000',
  netPnl: netPnl,
  stopLoss: '66000.000000000000',
  takeProfit: '69000.000000000000',
  originalStopLoss: '65800.000000000000',
  originalTakeProfit: '69000.000000000000',
  breakevenPrice: '66870.000000000000',
  onDemoAccount: onDemoAccount,
);

PlanDetail planDetailOf(
  String id, {
  String base = 'BTC',
  Market market = Market.futures,
  PlanDirection direction = PlanDirection.long,
  PlanStatus status = PlanStatus.executed,
  PlanPosition? position,
  bool editable = false,
  bool blocks = false,
  List<PlanWarning> warnings = const [],
  String entryType = 'LIMIT',
}) => PlanDetail(
  id: id,
  pairId: 'pair-$base',
  market: market,
  direction: direction,
  entryType: entryType,
  status: status,
  editable: editable,
  blocksActivation: blocks,
  entryPrice: '66800.000000000000',
  stopLoss: '65800.000000000000',
  takeProfit: '69000.000000000000',
  capital: '1000.000000000000',
  riskPercent: '1.500000000000',
  leverage: market == Market.futures ? 5 : null,
  analysisTimeframe: '4h',
  snapshot: const PlanSnapshot(
    positionQuantity: '0.015000000000',
    riskAmount: '15.000000000000',
    riskRewardRatio: '2.200000000000',
    estimatedLiquidationPrice: '60150.000000000000',
  ),
  warnings: warnings,
  statusHistory: [
    PlanStatusChange(status: PlanStatus.draft, at: now),
    if (status != PlanStatus.draft) PlanStatusChange(status: status, at: now),
  ],
  position: position,
);

CloseEstimate estimateOf({String net = '4.850000000000'}) => CloseEstimate(
  currentPrice: '67210.000000000000',
  estimatedExitPrice: '67190.000000000000',
  priceResult: '5.850000000000',
  entryFee: '0.501000000000',
  estimatedExitFee: '0.503000000000',
  fundingSoFar: '-0.300000000000',
  estimatedNetPnl: net,
  at: now,
);

/// `/plans/{id}` and its actions in memory, with one queued failure per
/// method name.
class FakePlanDetailApi implements PlanDetailApi {
  final Map<String, PlanDetail> plans = {
    'p1': planDetailOf('p1', status: PlanStatus.active),
    'p2': planDetailOf('p2', position: positionOf()),
    'd1': planDetailOf(
      'd1',
      status: PlanStatus.draft,
      editable: true,
      entryType: 'MARKET',
    ),
  };
  final List<String> calls = [];
  final Map<String, Object> failNext = {};
  CloseEstimate estimate = estimateOf();

  void _fail(String method) {
    final error = failNext.remove(method);
    if (error != null) throw error;
  }

  PlanDetail _get(String id) =>
      plans[id] ?? (throw problem(404, 'RESOURCE_NOT_FOUND', 'MSG41'));

  @override
  Future<PlanDetail> plan(String id) async {
    calls.add('plan $id');
    _fail('plan');
    return _get(id);
  }

  @override
  Future<PlanDetail> activate(
    String id, {
    bool confirmDeviation = false,
  }) async {
    calls.add('activate $id $confirmDeviation');
    _fail('activate');
    final old = _get(id);
    return plans[id] = planDetailOf(
      id,
      status: PlanStatus.active,
      market: old.market,
      entryType: old.entryType,
    );
  }

  @override
  Future<PlanDetail> cancel(String id) async {
    calls.add('cancel $id');
    _fail('cancel');
    return plans[id] = planDetailOf(id, status: PlanStatus.cancelled);
  }

  @override
  Future<CloseEstimate> closeEstimate(String id) async {
    calls.add('estimate $id');
    _fail('estimate');
    return estimate;
  }

  @override
  Future<PlanDetail> closePosition(String id) async {
    calls.add('close $id');
    _fail('close');
    return plans[id] = planDetailOf(
      id,
      position: positionOf(
        status: PositionState.closed,
        closeReason: CloseReason.manual,
        netPnl: '4.850000000000',
      ),
    );
  }

  @override
  Future<PlanDetail> changeLevels(
    String id, {
    String? stopLoss,
    String? takeProfit,
  }) async {
    calls.add('levels $id $stopLoss $takeProfit');
    _fail('levels');
    return _get(id);
  }
}

JournalEntry journalOf(
  String id, {
  TradeSource source = TradeSource.simulated,
  PositionState status = PositionState.closed,
  String? netPnl = '18.400000000000',
  String base = 'BTC',
  Market market = Market.futures,
}) => JournalEntry(
  id: id,
  planId: source == TradeSource.simulated ? 'p2' : null,
  strategyId: 's1',
  strategyName: 'Breakout',
  pairId: 'pair-$base',
  market: market,
  direction: PlanDirection.long,
  source: source,
  status: status,
  leverage: market == Market.futures ? 5 : null,
  entryPrice: '66800.000000000000',
  quantity: '0.015000000000',
  entryTime: now.subtract(const Duration(days: 1)),
  entryFee: '0.501000000000',
  exitPrice: status == PositionState.closed ? '69000.000000000000' : null,
  exitTime: status == PositionState.closed ? now : null,
  closeReason: status == PositionState.closed ? CloseReason.takeProfit : null,
  realizedPnl: status == PositionState.closed ? '19.900000000000' : null,
  feeAmount: status == PositionState.closed ? '1.200000000000' : null,
  fundingFeeAmount: '-0.300000000000',
  netPnl: status == PositionState.closed ? netPnl : null,
);

/// `/journal` and `/strategies` in memory.
class FakeJournalApi implements JournalApi {
  List<JournalEntry> entries = [
    journalOf('j1'),
    journalOf('j2', source: TradeSource.manual, netPnl: '-3.100000000000'),
    journalOf('j3', status: PositionState.open),
  ];
  final Map<String, JournalDetail> details = {};
  final List<String> calls = [];
  final List<Map<String, Object?>> reviews = [];
  final Map<String, Object> failNext = {};

  void _fail(String method) {
    final error = failNext.remove(method);
    if (error != null) throw error;
  }

  JournalDetail _detail(String id) =>
      details[id] ??
      JournalDetail(
        entry: entries.firstWhere(
          (e) => e.id == id,
          orElse: () => throw problem(404, 'RESOURCE_NOT_FOUND', 'MSG41'),
        ),
        setupDescription: 'Breakout above 66k',
      );

  @override
  Future<JournalPage> list({
    JournalFilter filter = const JournalFilter(),
    DateTime? from,
    DateTime? to,
    int page = 1,
    int pageSize = 20,
  }) async {
    calls.add(
      'list ${filter.source?.wire} ${filter.result?.wire} '
      '${from?.toIso8601String().substring(0, 10)} '
      '${to?.toIso8601String().substring(0, 10)} $page',
    );
    _fail('list');
    final rows = [
      for (final e in entries)
        if ((filter.source == null || e.source == filter.source) &&
            (filter.result == null || e.result == filter.result) &&
            (filter.market == null || e.market == filter.market) &&
            (filter.pairId == null || e.pairId == filter.pairId))
          e,
    ];
    return JournalPage(
      items: rows.skip((page - 1) * pageSize).take(pageSize).toList(),
      page: page,
      pageSize: pageSize,
      total: rows.length,
    );
  }

  /// What the last record or edit sent.
  ManualTradeInput? recorded;

  JournalDetail _saved(String id, ManualTradeInput input) {
    final entry = JournalEntry(
      id: id,
      strategyId: input.strategyId,
      pairId: input.pairId,
      market: input.market,
      direction: input.direction,
      source: TradeSource.manual,
      status: input.exitPrice == null
          ? PositionState.open
          : PositionState.closed,
      leverage: input.leverage,
      entryPrice: input.entryPrice,
      quantity: input.quantity,
      entryTime: input.entryTime,
      stopLoss: input.stopLoss,
      takeProfit: input.takeProfit,
      exitPrice: input.exitPrice,
      exitTime: input.exitTime,
      feeAmount: input.feeAmount,
      netPnl: input.exitPrice == null ? null : '10.000000000000',
    );
    entries = [
      for (final e in entries)
        if (e.id != id) e,
      entry,
    ];
    return details[id] = JournalDetail(
      entry: entry,
      setupDescription: input.setupDescription,
      lessonsLearned: input.lessonsLearned,
      mistakes: input.mistakes,
    );
  }

  @override
  Future<JournalDetail> record(ManualTradeInput input) async {
    calls.add('record ${input.pairId}');
    recorded = input;
    _fail('save');
    return _saved('m-new', input);
  }

  @override
  Future<JournalDetail> edit(String id, ManualTradeInput input) async {
    calls.add('edit $id');
    recorded = input;
    _fail('save');
    return _saved(id, input);
  }

  @override
  Future<JournalDetail> entry(String id) async {
    calls.add('entry $id');
    _fail('entry');
    return _detail(id);
  }

  @override
  Future<JournalDetail> review(
    String id, {
    String? strategyId,
    String? setupDescription,
    String? lessonsLearned,
    String? mistakes,
    String? chartImagePublicId,
  }) async {
    calls.add('review $id');
    _fail('review');
    reviews.add({
      'strategyId': strategyId,
      'setupDescription': setupDescription,
      'lessonsLearned': lessonsLearned,
      'mistakes': mistakes,
      // As the adapter: left out when null.
      'chartImagePublicId': ?chartImagePublicId,
    });
    return details[id] = JournalDetail(
      entry: _detail(id).entry,
      setupDescription: setupDescription,
      lessonsLearned: lessonsLearned,
      mistakes: mistakes,
      chartImageUrl: chartImagePublicId == null
          ? null
          : '$storageBase/v2/$chartImagePublicId.png',
    );
  }

  /// The storage's addresses (Cloudinary's shape).
  static const storageBase = 'https://res.cloudinary.com/demo/image/upload';

  int maxBytes = 5 * 1024 * 1024;
  final List<String> uploads = [];

  /// Each upload fails while this holds.
  bool refuseUploads = false;

  /// An upload stops at half way until this completes.
  Completer<void>? holdUpload;

  @override
  Future<ChartImageForm> chartImageForm(String id) async {
    calls.add('chartImageForm $id');
    _fail('chartImageForm');
    return ChartImageForm(
      uploadUrl: 'https://api.cloudinary.com/v1_1/demo/image/upload',
      apiKey: 'key',
      timestamp: 1,
      signature: 'sig',
      publicId:
          'cryptopilot/journal/owner/'
          '0b6f1c2e-1111-4222-8333-${(uploads.length + 1).toString().padLeft(12, '0')}',
      allowedFormats: const ['jpg', 'jpeg', 'png', 'webp'],
      maxBytes: maxBytes,
    );
  }

  @override
  Future<void> uploadChartImage(
    ChartImageForm form,
    String path, {
    void Function(double share)? onProgress,
  }) async {
    calls.add('upload $path');
    if (refuseUploads) throw const ChartImageRefused();
    onProgress?.call(0.5);
    if (holdUpload case final hold?) await hold.future;
    onProgress?.call(1);
    uploads.add(form.publicId);
  }

  @override
  Future<void> delete(String id) async {
    calls.add('delete $id');
    _fail('delete');
    entries = [
      for (final e in entries)
        if (e.id != id) e,
    ];
  }

  @override
  Future<List<Strategy>> strategies() async {
    calls.add('strategies');
    return const [
      Strategy(id: 's1', name: 'Breakout'),
      Strategy(id: 's2', name: 'Pullback'),
    ];
  }
}

/// The calculation `/plans/calculate` answers for [inputs] in the fakes: the
/// sizes of a 1000 USDT account, a BLOCKING warning when [blocking].
PlanCalculation calculationOf({
  bool blocking = false,
  String entry = '66800',
  String? expectedFill,
}) => PlanCalculation(
  entryPrice: entry,
  expectedFillPrice: expectedFill,
  capital: '1000.000000000000',
  riskPercent: '1.000',
  snapshot: const PlanSnapshot(
    positionQuantity: '0.010000000000',
    notionalValue: '668.000000000000',
    initialMargin: '133.600000000000',
    maintenanceMarginRateUsed: '0.004000000000',
    riskAmount: '10.000000000000',
    rewardAmount: '22.000000000000',
    riskRewardRatio: '2.200000000000',
    estimatedLiquidationPrice: '53700.000000000000',
    estimatedEntryFee: '0.133600000000',
    estimatedStopLossExitFee: '0.263200000000',
    estimatedTakeProfitExitFee: '0.276000000000',
    estimatedSlippage: '0.033400000000',
    lossAtStopLoss: '10.430200000000',
    feeShareOfRisk: '0.043000000000',
    netRiskReward: '2.050000000000',
  ),
  warnings: [
    const PlanWarning(
      type: 'LOW_RR',
      severity: WarningSeverity.warning,
      message: 'The reward is small for the risk.',
    ),
    if (blocking)
      const PlanWarning(
        type: 'INSUFFICIENT_CAPITAL',
        severity: WarningSeverity.blocking,
        message: 'The margin is above your capital.',
      ),
  ],
  blocksActivation: blocking,
);

/// The MSG51 refusal of a MARKET activation, with its members.
ProblemFailure deviationToConfirm() => const ProblemFailure(
  ApiProblem(
    status: 400,
    code: 'ENTRY_DEVIATION_CONFIRMATION_REQUIRED',
    messageCode: 'MSG51',
    messageArgs: ['0.32', '0.014', '1.85'],
    extensions: {
      'deviationR': '0.32',
      'maxDeviationR': '0.75',
      'expectedFillPrice': '67120.5',
      'positionQuantity': '0.014',
      'riskRewardRatio': '1.85',
      'netRiskReward': '1.71',
    },
  ),
);

/// SCR-17 in memory: each call recorded, one queued failure per method name,
/// and [hold] to keep a calculation on its way.
class FakePlanFormApi implements PlanFormApi {
  final List<String> calls = [];
  final List<PlanInputs> calculated = [];
  final Map<String, Object> failNext = {};
  PlanCalculation result = calculationOf();
  Completer<void>? hold;

  /// What the last save sent: pair or id, inputs, activate, confirm.
  (String, PlanInputs, bool, bool)? saved;

  void _fail(String method) {
    final error = failNext.remove(method);
    if (error != null) throw error;
  }

  @override
  Future<PlanCalculation> calculate(String pairId, PlanInputs inputs) async {
    calls.add('calculate $pairId');
    calculated.add(inputs);
    if (hold case final gate?) await gate.future;
    _fail('calculate');
    return result;
  }

  PlanDetail _plan(
    String id,
    String pairId,
    PlanInputs inputs, {
    required bool activate,
  }) => PlanDetail(
    id: id,
    pairId: pairId,
    market: inputs.market,
    direction: inputs.direction,
    entryType: inputs.entryType.wire,
    status: !activate
        ? PlanStatus.draft
        : inputs.entryType == PlanEntryType.market
        ? PlanStatus.executed
        : PlanStatus.active,
    editable: !activate,
    blocksActivation: false,
    entryPrice: inputs.entryPrice ?? '66800',
    stopLoss: inputs.stopLoss,
    takeProfit: inputs.takeProfit,
    capital: '1000',
    riskPercent: inputs.riskPercent ?? '1',
    leverage: inputs.leverage,
    snapshot: result.snapshot,
    statusHistory: [PlanStatusChange(status: PlanStatus.draft, at: now)],
  );

  @override
  Future<PlanDetail> create(
    String pairId,
    PlanInputs inputs, {
    bool activate = false,
    bool confirmDeviation = false,
  }) async {
    calls.add('create $pairId $activate $confirmDeviation');
    saved = (pairId, inputs, activate, confirmDeviation);
    _fail('save');
    return _plan('new-1', pairId, inputs, activate: activate);
  }

  @override
  Future<PlanDetail> update(
    String id,
    PlanInputs inputs, {
    bool activate = false,
    bool confirmDeviation = false,
  }) async {
    calls.add('update $id $activate $confirmDeviation');
    saved = (id, inputs, activate, confirmDeviation);
    _fail('save');
    return _plan(id, 'pair-BTC', inputs, activate: activate);
  }
}
