import 'package:decimal/decimal.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/json/json_read.dart';
import '../../market/domain/market.dart';
import 'plan.dart';
import 'plan_detail.dart';

/// The entry of a plan (D-111): LIMIT and STOP are priced by the Trader, a
/// MARKET entry by the server at the current price.
enum PlanEntryType {
  limit('LIMIT'),
  market('MARKET'),
  stop('STOP');

  const PlanEntryType(this.wire);

  final String wire;

  /// LIMIT and STOP carry an entry price and may carry an invalidation price.
  bool get priced => this != PlanEntryType.market;

  static PlanEntryType decode(String value) => values.firstWhere(
    (type) => type.wire == value,
    orElse: () => throw DecodeException('entry type $value is unknown'),
  );
}

/// The analysis timeframes a plan may name (`AnalysisTimeframe`, D-112).
const planTimeframes = ['15m', '1h', '4h', '1d'];

/// `ENTRY_DEVIATION_BLOCK_R` (BR-69): a plan's own limit may only be lower.
const entryDeviationMaxR = '0.75';

/// The longest note the backend takes.
const planNoteMax = 1000;

/// The analysis timeframe a new plan starts on, from the Trader's trading
/// style as the backend defaults it (D-112): scalping 15m, swing and
/// position 4h, anything else 1h. [style] is the profile's wire value.
String timeframeOfStyle(String? style) => switch (style) {
  'SCALPING' => '15m',
  'SWING' || 'POSITION' => '4h',
  _ => '1h',
};

/// The SCR-17 form as typed (SRS 3.5.1). Text fields keep what the Trader
/// typed; [check] turns them into the request.
class PlanDraft {
  const PlanDraft({
    this.market = Market.spot,
    this.direction = PlanDirection.long,
    this.entryType = PlanEntryType.limit,
    this.entryPrice = '',
    this.stopLoss = '',
    this.takeProfit = '',
    this.riskPercent = '',
    this.leverage = '',
    this.expiresAt,
    this.note = '',
    this.invalidationPrice = '',
    this.maxEntryDeviationR = '',
    this.analysisTimeframe,
  });

  /// A stored DRAFT as form values, without the scale padding.
  factory PlanDraft.ofPlan(PlanDetail plan) {
    final entryType = PlanEntryType.decode(plan.entryType);
    return PlanDraft(
      market: plan.market,
      direction: plan.direction,
      entryType: entryType,
      entryPrice: entryType.priced ? _trimmed(plan.entryPrice) : '',
      stopLoss: _trimmed(plan.stopLoss),
      takeProfit: _trimmed(plan.takeProfit),
      riskPercent: _trimmed(plan.riskPercent),
      leverage: plan.market == Market.futures && plan.leverage != null
          ? '${plan.leverage}'
          : '',
      expiresAt: plan.expiresAt,
      note: plan.note ?? '',
      invalidationPrice: _trimmed(plan.invalidationPrice),
      maxEntryDeviationR: _trimmed(plan.maxEntryDeviationR),
      analysisTimeframe: planTimeframes.contains(plan.analysisTimeframe)
          ? plan.analysisTimeframe
          : null,
    );
  }

  final Market market;
  final PlanDirection direction;
  final PlanEntryType entryType;

  /// The limit price, or the stop price of a STOP entry.
  final String entryPrice;
  final String stopLoss;
  final String takeProfit;

  /// Empty: the profile's default.
  final String riskPercent;

  /// Futures only; empty is 1x.
  final String leverage;

  /// Null: the server's 7 days for LIMIT and STOP, none for MARKET.
  final DateTime? expiresAt;
  final String note;

  /// LIMIT and STOP only; empty is none.
  final String invalidationPrice;

  /// In R; empty is the system's limit.
  final String maxEntryDeviationR;

  /// Null: the trading style's, chosen by the server.
  final String? analysisTimeframe;

  PlanDraft copyWith({
    Market? market,
    PlanDirection? direction,
    PlanEntryType? entryType,
    String? entryPrice,
    String? stopLoss,
    String? takeProfit,
    String? riskPercent,
    String? leverage,
    DateTime? expiresAt,
    bool clearExpiry = false,
    String? note,
    String? invalidationPrice,
    String? maxEntryDeviationR,
    String? analysisTimeframe,
  }) => PlanDraft(
    market: market ?? this.market,
    direction: direction ?? this.direction,
    entryType: entryType ?? this.entryType,
    entryPrice: entryPrice ?? this.entryPrice,
    stopLoss: stopLoss ?? this.stopLoss,
    takeProfit: takeProfit ?? this.takeProfit,
    riskPercent: riskPercent ?? this.riskPercent,
    leverage: leverage ?? this.leverage,
    expiresAt: clearExpiry ? null : expiresAt ?? this.expiresAt,
    note: note ?? this.note,
    invalidationPrice: invalidationPrice ?? this.invalidationPrice,
    maxEntryDeviationR: maxEntryDeviationR ?? this.maxEntryDeviationR,
    analysisTimeframe: analysisTimeframe ?? this.analysisTimeframe,
  );
}

String _trimmed(String? value) {
  if (value == null) return '';
  return Decimal.tryParse(value)?.toString() ?? value;
}

/// The request fields; the server's `errors` use the same names.
enum PlanField {
  direction,
  entryPrice,
  stopLoss,
  takeProfit,

  /// Only the server's: the profile has no default capital (D-121).
  capital,
  riskPercent,
  leverage,
  expiresAt,
  note,
  invalidationPrice,
  maxEntryDeviationR,
  analysisTimeframe;

  static PlanField? of(String name) =>
      values.where((field) => field.name == name).firstOrNull;
}

/// Why a field is refused; the words are the screen's.
enum PlanFieldError {
  /// MSG01.
  required,
  number,
  positive,

  /// MSG15, risk % from 0.1 to 10.
  range,
  leverage,

  /// BR-26: above the bracket's maximum, or no brackets (MSG15).
  leverageMax,

  /// MSG16, BR-22: the price order.
  order,

  /// MSG16 on a level: out of order, or already reached by the price.
  levels,
  future,

  /// At most [planNoteMax] characters.
  tooLong,

  /// Above 0 and at most [entryDeviationMaxR] (BR-69).
  deviation,

  /// MSG16, BR-68: not beyond the last price.
  invalidationSide,

  /// MSG16, D-111: the price has already reached the stop entry.
  stopReached,
}

/// The values `/plans/calculate`, `POST /plans` and `PUT /plans/{id}` take,
/// without the pair and the save flags. Prices are decimal texts, the
/// leverage a whole number (D-134).
class PlanInputs {
  const PlanInputs({
    required this.market,
    required this.direction,
    required this.entryType,
    required this.stopLoss,
    required this.takeProfit,
    this.entryPrice,
    this.riskPercent,
    this.leverage,
    this.expiresAt,
    this.note,
    this.invalidationPrice,
    this.maxEntryDeviationR,
    this.analysisTimeframe,
  });

  final Market market;
  final PlanDirection direction;
  final PlanEntryType entryType;
  final String? entryPrice;
  final String stopLoss;
  final String takeProfit;
  final String? riskPercent;
  final int? leverage;
  final DateTime? expiresAt;
  final String? note;
  final String? invalidationPrice;
  final String? maxEntryDeviationR;
  final String? analysisTimeframe;

  /// The body members; an absent value is left out (the server's default).
  Map<String, Object?> toJson() => {
    'market': market.wire,
    'direction': direction.wire,
    'entryType': entryType.wire,
    'entryPrice': ?entryPrice,
    'stopLoss': stopLoss,
    'takeProfit': takeProfit,
    'riskPercent': ?riskPercent,
    'leverage': ?leverage,
    'expiresAt': ?expiresAt?.toUtc().toIso8601String(),
    'note': ?note,
    'invalidationPrice': ?invalidationPrice,
    'maxEntryDeviationR': ?maxEntryDeviationR,
    'analysisTimeframe': ?analysisTimeframe,
  };

  /// Equal inputs make the same request: no second calculation.
  String get key => toJson().toString();

  @override
  bool operator ==(Object other) => other is PlanInputs && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// The result of [check]: the inputs, or the error of each refused field.
sealed class PlanCheck {
  const PlanCheck();
}

class PlanChecked extends PlanCheck {
  const PlanChecked(this.inputs);

  final PlanInputs inputs;
}

class PlanRefused extends PlanCheck {
  const PlanRefused(this.errors);

  final Map<PlanField, PlanFieldError> errors;
}

final _decimal = RegExp(r'^\d{1,16}(\.\d{1,12})?$');
final _percent = RegExp(r'^\d{1,2}(\.\d{1,3})?$');
final _rMultiple = RegExp(r'^\d{1,4}(\.\d{1,8})?$');
final _whole = RegExp(r'^\d+$');

/// A price typed as the server takes it: a plain positive decimal, or null.
String? typedPrice(String raw) {
  final value = raw.trim();
  if (!_decimal.hasMatch(value)) return null;
  return Decimal.parse(value) == Decimal.zero ? null : value;
}

/// The client mirror of the request rules (CR-05, as the web's
/// `plan-form.ts`): required fields, ranges (BR-30, BR-69), Spot long only
/// (BR-21) and the price order (BR-22) are checked before the server is
/// called; the server checks again. Where the invalidation price lies
/// against the last price (BR-68) and whether a stop entry is reached only
/// the server can tell.
PlanCheck check(PlanDraft draft, DateTime now) {
  final errors = <PlanField, PlanFieldError>{};
  String price(PlanField field, String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      errors[field] = PlanFieldError.required;
    } else if (!_decimal.hasMatch(value)) {
      errors[field] = PlanFieldError.number;
    } else if (Decimal.parse(value) == Decimal.zero) {
      errors[field] = PlanFieldError.positive;
    }
    return value;
  }

  final priced = draft.entryType.priced;
  final entry = priced ? price(PlanField.entryPrice, draft.entryPrice) : '';
  final stop = price(PlanField.stopLoss, draft.stopLoss);
  final take = price(PlanField.takeProfit, draft.takeProfit);
  final invalidation = priced && draft.invalidationPrice.trim().isNotEmpty
      ? price(PlanField.invalidationPrice, draft.invalidationPrice)
      : '';

  final risk = draft.riskPercent.trim();
  if (risk.isNotEmpty) {
    if (!_percent.hasMatch(risk)) {
      errors[PlanField.riskPercent] = PlanFieldError.number;
    } else {
      final value = Decimal.parse(risk);
      if (value < Decimal.parse('0.1') || value > Decimal.fromInt(10)) {
        errors[PlanField.riskPercent] = PlanFieldError.range;
      }
    }
  }

  final deviation = draft.maxEntryDeviationR.trim();
  if (deviation.isNotEmpty) {
    if (!_rMultiple.hasMatch(deviation)) {
      errors[PlanField.maxEntryDeviationR] = PlanFieldError.number;
    } else {
      final value = Decimal.parse(deviation);
      if (value == Decimal.zero || value > Decimal.parse(entryDeviationMaxR)) {
        errors[PlanField.maxEntryDeviationR] = PlanFieldError.deviation;
      }
    }
  }

  int? leverage;
  if (draft.market == Market.futures) {
    final raw = draft.leverage.trim();
    if (raw.isNotEmpty) {
      final value = _whole.hasMatch(raw) ? int.tryParse(raw) : null;
      if (value == null || value < 1) {
        errors[PlanField.leverage] = PlanFieldError.leverage;
      } else {
        leverage = value;
      }
    }
  }
  if (draft.market == Market.spot && draft.direction == PlanDirection.short) {
    errors[PlanField.direction] = PlanFieldError.required;
  }
  if (draft.note.length > planNoteMax) {
    errors[PlanField.note] = PlanFieldError.tooLong;
  }
  final expiry = draft.expiresAt;
  if (expiry != null && !expiry.isAfter(now)) {
    errors[PlanField.expiresAt] = PlanFieldError.future;
  }

  // BR-22: LONG stop < entry < take; SHORT take < entry < stop. A STOP
  // entry is ordered by its stop price like a limit.
  if (priced && !errors.containsKey(PlanField.entryPrice)) {
    final long = draft.direction == PlanDirection.long;
    final at = Decimal.parse(entry);
    if (!errors.containsKey(PlanField.stopLoss)) {
      final sl = Decimal.parse(stop);
      if (long ? sl >= at : sl <= at) {
        errors[PlanField.stopLoss] = PlanFieldError.order;
      }
    }
    if (!errors.containsKey(PlanField.takeProfit)) {
      final tp = Decimal.parse(take);
      if (long ? tp <= at : tp >= at) {
        errors[PlanField.takeProfit] = PlanFieldError.order;
      }
    }
  }

  if (errors.isNotEmpty) return PlanRefused(errors);
  final note = draft.note.trim();
  return PlanChecked(
    PlanInputs(
      market: draft.market,
      direction: draft.direction,
      entryType: draft.entryType,
      entryPrice: priced ? entry : null,
      stopLoss: stop,
      takeProfit: take,
      riskPercent: risk.isEmpty ? null : risk,
      leverage: leverage,
      expiresAt: expiry,
      note: note.isEmpty ? null : note,
      invalidationPrice: invalidation.isEmpty ? null : invalidation,
      maxEntryDeviationR: deviation.isEmpty ? null : deviation,
      analysisTimeframe: draft.analysisTimeframe,
    ),
  );
}

/// A server field error as the form shows it: MSG16 is the price order, on
/// the invalidation price its side of the last price, on the entry a stop
/// already reached, on a level the order or a level already reached; MSG15
/// a range (the server sends no bounds, M-11); anything else required.
PlanFieldError serverFieldError(PlanField field, String messageCode) {
  if (messageCode == 'MSG16') {
    return switch (field) {
      PlanField.invalidationPrice => PlanFieldError.invalidationSide,
      PlanField.entryPrice => PlanFieldError.stopReached,
      PlanField.stopLoss || PlanField.takeProfit => PlanFieldError.levels,
      _ => PlanFieldError.order,
    };
  }
  if (messageCode != 'MSG15') return PlanFieldError.required;
  return switch (field) {
    PlanField.riskPercent => PlanFieldError.range,
    PlanField.leverage => PlanFieldError.leverageMax,
    PlanField.note => PlanFieldError.tooLong,
    PlanField.maxEntryDeviationR => PlanFieldError.deviation,
    _ => PlanFieldError.positive,
  };
}

/// What `POST /plans/calculate` answers: the live risk panel (BR-23…BR-29),
/// nothing saved.
class PlanCalculation {
  const PlanCalculation({
    required this.snapshot,
    required this.blocksActivation,
    this.entryPrice,
    this.expectedFillPrice,
    this.capital,
    this.riskPercent,
    this.warnings = const [],
  });

  /// The typed entry, or the current price of a MARKET entry.
  final String? entryPrice;

  /// The current price moved by the slippage (MARKET).
  final String? expectedFillPrice;

  /// The profile's default capital the plan is sized on (D-121).
  final String? capital;
  final String? riskPercent;
  final PlanSnapshot snapshot;
  final List<PlanWarning> warnings;

  /// A BLOCKING warning: Save and Activate is refused (MSG18).
  final bool blocksActivation;
}

PlanCalculation decodePlanCalculation(Object? body) {
  final json = asJsonObject(body, 'calculation');
  final warnings = json['warnings'];
  if (warnings != null && warnings is! List) {
    throw const DecodeException('warnings is not a list');
  }
  return PlanCalculation(
    entryPrice: decimalOrNull(json, 'entryPrice'),
    expectedFillPrice: decimalOrNull(json, 'expectedFillPrice'),
    capital: decimalOrNull(json, 'capital'),
    riskPercent: decimalOrNull(json, 'riskPercent'),
    snapshot: decodePlanSnapshot(json['snapshot']),
    warnings: [
      for (final warning in (warnings as List<Object?>?) ?? const <Object?>[])
        decodePlanWarning(warning),
    ],
    blocksActivation: readBool(json, 'blocksActivation'),
  );
}

/// The expected fill when it differs from the entry the panel shows.
String? shownExpectedFill(String? entry, String? expected) {
  if (expected == null) return null;
  final a = entry == null ? null : Decimal.tryParse(entry);
  final b = Decimal.tryParse(expected);
  return a != null && b != null && a == b ? null : expected;
}

/// The MSG51 or MSG52 refusal of a MARKET activation (BR-69), read from the
/// problem's members so the dialog needs no second call.
sealed class EntryDeviation {
  const EntryDeviation({required this.deviationR, required this.maxDeviationR});

  final String deviationR;
  final String maxDeviationR;
}

/// MSG51: confirm, then send again with `confirmDeviation`.
class DeviationToConfirm extends EntryDeviation {
  const DeviationToConfirm({
    required super.deviationR,
    required super.maxDeviationR,
    required this.expectedFillPrice,
    required this.positionQuantity,
    required this.riskRewardRatio,
    this.netRiskReward,
  });

  final String expectedFillPrice;
  final String positionQuantity;
  final String riskRewardRatio;
  final String? netRiskReward;
}

/// MSG52: no confirmation lifts it.
class DeviationRefused extends EntryDeviation {
  const DeviationRefused({
    required super.deviationR,
    required super.maxDeviationR,
    required this.takeProfitReached,
  });

  final bool takeProfitReached;
}

/// The deviation [failure] carries, or null for any other failure (or a
/// body without its members, shown as the plain message then).
EntryDeviation? entryDeviationOf(ApiFailure failure) {
  if (failure is! ProblemFailure) return null;
  final members = failure.problem.extensions;
  String? decimal(String key) {
    final value = members[key];
    return value != null && Decimal.tryParse(value) != null ? value : null;
  }

  final deviation = decimal('deviationR');
  final max = decimal('maxDeviationR');
  if (deviation == null || max == null) return null;
  switch (failure.code) {
    case 'ENTRY_DEVIATION_CONFIRMATION_REQUIRED':
      final fill = decimal('expectedFillPrice');
      final quantity = decimal('positionQuantity');
      final rr = decimal('riskRewardRatio');
      if (fill == null || quantity == null || rr == null) return null;
      return DeviationToConfirm(
        deviationR: deviation,
        maxDeviationR: max,
        expectedFillPrice: fill,
        positionQuantity: quantity,
        riskRewardRatio: rr,
        netRiskReward: decimal('netRiskReward'),
      );
    case 'ENTRY_DEVIATION_REFUSED':
      return DeviationRefused(
        deviationR: deviation,
        maxDeviationR: max,
        takeProfitReached: members['takeProfitReached'] == 'true',
      );
  }
  return null;
}
