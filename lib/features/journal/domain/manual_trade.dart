import 'package:decimal/decimal.dart';

import '../../market/domain/market.dart';
import '../../plans/domain/plan.dart';
import 'journal.dart';

/// The fields of SCR-22, as `ManualTradeRequest` names them.
enum ManualField {
  market,
  pairId,
  direction,
  leverage,
  entryPrice,
  quantity,
  entryTime,
  stopLoss,
  takeProfit,
  exitPrice,
  exitTime,
  feeAmount,
  fundingFeeAmount,
  strategyId,
  setupDescription,
  lessonsLearned,
  mistakes;

  static ManualField? of(String name) =>
      values.where((field) => field.name == name).firstOrNull;
}

/// Why a field is refused, by the form or by the server (UC-24).
enum ManualError {
  /// MSG01.
  required,

  /// Greater than 0 (fees: 0 or more).
  positive,

  /// A signed decimal (funding).
  signed,

  /// A whole number from 1 to [manualLeverageMax].
  leverage,

  /// The entry time is in the future.
  future,

  /// The exit time is not after the entry or is in the future.
  exitOrder,

  /// MSG16, BR-22: a stop loss or take profit on the wrong side.
  side,

  /// MSG16: a Spot trade is LONG only.
  spotShort,

  /// MSG15 on a pair or strategy the server does not know.
  unknown,

  /// MSG15, any other range.
  range,
}

/// The largest leverage a manual trade takes.
const manualLeverageMax = 125;

/// The SCR-22 form as typed: decimals as text, times as instants.
class ManualDraft {
  const ManualDraft({
    this.market = Market.spot,
    this.pairId,
    this.direction = PlanDirection.long,
    this.leverage = '',
    this.entryPrice = '',
    this.quantity = '',
    this.entryTime,
    this.stopLoss = '',
    this.takeProfit = '',
    this.exitPrice = '',
    this.exitTime,
    this.feeAmount = '',
    this.fundingFeeAmount = '',
    this.strategyId,
    this.setupDescription = '',
    this.lessonsLearned = '',
    this.mistakes = '',
  });

  /// The manual trade being edited.
  factory ManualDraft.ofDetail(JournalDetail detail) {
    final t = detail.entry;
    return ManualDraft(
      market: t.market,
      pairId: t.pairId,
      direction: t.direction,
      leverage: t.leverage == null ? '' : '${t.leverage}',
      entryPrice: _plain(t.entryPrice),
      quantity: _plain(t.quantity),
      entryTime: t.entryTime,
      stopLoss: _plain(t.stopLoss),
      takeProfit: _plain(t.takeProfit),
      exitPrice: _plain(t.exitPrice),
      exitTime: t.exitTime,
      feeAmount: _plain(t.feeAmount),
      fundingFeeAmount: _plain(t.fundingFeeAmount),
      strategyId: t.strategyId,
      setupDescription: detail.setupDescription ?? '',
      lessonsLearned: detail.lessonsLearned ?? '',
      mistakes: detail.mistakes ?? '',
    );
  }

  final Market market;
  final String? pairId;
  final PlanDirection direction;
  final String leverage;
  final String entryPrice;
  final String quantity;
  final DateTime? entryTime;
  final String stopLoss;
  final String takeProfit;
  final String exitPrice;
  final DateTime? exitTime;
  final String feeAmount;
  final String fundingFeeAmount;
  final String? strategyId;
  final String setupDescription;
  final String lessonsLearned;
  final String mistakes;

  ManualDraft copyWith({
    Market? market,
    String? pairId,
    bool clearPair = false,
    PlanDirection? direction,
    String? leverage,
    String? entryPrice,
    String? quantity,
    DateTime? entryTime,
    String? stopLoss,
    String? takeProfit,
    String? exitPrice,
    DateTime? exitTime,
    bool clearExitTime = false,
    String? feeAmount,
    String? fundingFeeAmount,
    String? strategyId,
    bool clearStrategy = false,
    String? setupDescription,
    String? lessonsLearned,
    String? mistakes,
  }) => ManualDraft(
    market: market ?? this.market,
    pairId: clearPair ? null : pairId ?? this.pairId,
    direction: direction ?? this.direction,
    leverage: leverage ?? this.leverage,
    entryPrice: entryPrice ?? this.entryPrice,
    quantity: quantity ?? this.quantity,
    entryTime: entryTime ?? this.entryTime,
    stopLoss: stopLoss ?? this.stopLoss,
    takeProfit: takeProfit ?? this.takeProfit,
    exitPrice: exitPrice ?? this.exitPrice,
    exitTime: clearExitTime ? null : exitTime ?? this.exitTime,
    feeAmount: feeAmount ?? this.feeAmount,
    fundingFeeAmount: fundingFeeAmount ?? this.fundingFeeAmount,
    strategyId: clearStrategy ? null : strategyId ?? this.strategyId,
    setupDescription: setupDescription ?? this.setupDescription,
    lessonsLearned: lessonsLearned ?? this.lessonsLearned,
    mistakes: mistakes ?? this.mistakes,
  );
}

String _plain(String? value) {
  if (value == null) return '';
  return Decimal.tryParse(value)?.toString() ?? value;
}

/// What `POST /journal` and `PUT /journal/{id}` take. Decimals are text,
/// the leverage a whole number (D-134), times ISO UTC.
class ManualTradeInput {
  const ManualTradeInput({
    required this.pairId,
    required this.market,
    required this.direction,
    required this.entryPrice,
    required this.quantity,
    required this.entryTime,
    this.leverage,
    this.stopLoss,
    this.takeProfit,
    this.exitPrice,
    this.exitTime,
    this.feeAmount,
    this.fundingFeeAmount,
    this.strategyId,
    this.setupDescription,
    this.lessonsLearned,
    this.mistakes,
  });

  final String pairId;
  final Market market;
  final PlanDirection direction;
  final int? leverage;
  final String entryPrice;
  final String quantity;
  final DateTime entryTime;
  final String? stopLoss;
  final String? takeProfit;
  final String? exitPrice;
  final DateTime? exitTime;
  final String? feeAmount;
  final String? fundingFeeAmount;
  final String? strategyId;
  final String? setupDescription;
  final String? lessonsLearned;
  final String? mistakes;

  /// An edit replaces every field: an absent value is sent as null.
  Map<String, Object?> toJson() => {
    'pairId': pairId,
    'market': market.wire,
    'direction': direction.wire,
    'leverage': leverage,
    'entryPrice': entryPrice,
    'quantity': quantity,
    'entryTime': entryTime.toUtc().toIso8601String(),
    'stopLoss': stopLoss,
    'takeProfit': takeProfit,
    'exitPrice': exitPrice,
    'exitTime': exitTime?.toUtc().toIso8601String(),
    'feeAmount': feeAmount,
    'fundingFeeAmount': fundingFeeAmount,
    'strategyId': strategyId,
    'setupDescription': setupDescription,
    'lessonsLearned': lessonsLearned,
    'mistakes': mistakes,
  };
}

sealed class ManualCheck {
  const ManualCheck();
}

class ManualChecked extends ManualCheck {
  const ManualChecked(this.input);

  final ManualTradeInput input;
}

class ManualRefused extends ManualCheck {
  const ManualRefused(this.errors);

  final Map<ManualField, ManualError> errors;
}

final _positive = RegExp(r'^\d{1,20}(\.\d{1,12})?$');
final _signed = RegExp(r'^-?\d{1,20}(\.\d{1,8})?$');
final _fee = RegExp(r'^\d{1,20}(\.\d{1,8})?$');
final _whole = RegExp(r'^\d+$');

/// Checks the form as the backend will (UC-24, BR-22), as the web's
/// `manual-trade.ts`: required fields, positive decimals, a past entry, an
/// exit after it with both exit fields or neither, the stop loss and take
/// profit on their side of the entry, Spot long only. The P/L is the
/// server's (BR-35) and is not computed here.
ManualCheck checkManual(ManualDraft draft, DateTime now) {
  final errors = <ManualField, ManualError>{};
  final futures = draft.market == Market.futures;
  String? decimal(ManualField field, String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    if (!_positive.hasMatch(value) || Decimal.parse(value) <= Decimal.zero) {
      errors[field] = ManualError.positive;
    }
    return value;
  }

  final pairId = draft.pairId;
  if (pairId == null || pairId.isEmpty) {
    errors[ManualField.pairId] = ManualError.required;
  }
  final entry = decimal(ManualField.entryPrice, draft.entryPrice);
  if (entry == null) errors[ManualField.entryPrice] = ManualError.required;
  final quantity = decimal(ManualField.quantity, draft.quantity);
  if (quantity == null) errors[ManualField.quantity] = ManualError.required;
  final stop = decimal(ManualField.stopLoss, draft.stopLoss);
  final take = decimal(ManualField.takeProfit, draft.takeProfit);
  final exit = decimal(ManualField.exitPrice, draft.exitPrice);

  final fee = draft.feeAmount.trim();
  if (fee.isNotEmpty && !_fee.hasMatch(fee)) {
    errors[ManualField.feeAmount] = ManualError.positive;
  }
  final funding = draft.fundingFeeAmount.trim();
  if (futures && funding.isNotEmpty && !_signed.hasMatch(funding)) {
    errors[ManualField.fundingFeeAmount] = ManualError.signed;
  }
  int? leverage;
  if (futures && draft.leverage.trim().isNotEmpty) {
    final raw = draft.leverage.trim();
    final value = _whole.hasMatch(raw) ? int.tryParse(raw) : null;
    if (value == null || value < 1 || value > manualLeverageMax) {
      errors[ManualField.leverage] = ManualError.leverage;
    } else {
      leverage = value;
    }
  }
  if (!futures && draft.direction == PlanDirection.short) {
    errors[ManualField.direction] = ManualError.spotShort;
  }

  final entryAt = draft.entryTime;
  if (entryAt == null) {
    errors[ManualField.entryTime] = ManualError.required;
  } else if (entryAt.isAfter(now)) {
    errors[ManualField.entryTime] = ManualError.future;
  }
  final exitAt = draft.exitTime;
  if (exit != null && exitAt == null) {
    errors[ManualField.exitTime] = ManualError.required;
  }
  if (exit == null && exitAt != null) {
    errors.putIfAbsent(ManualField.exitPrice, () => ManualError.required);
  }
  if (exitAt != null &&
      (exitAt.isAfter(now) || (entryAt != null && !exitAt.isAfter(entryAt)))) {
    errors[ManualField.exitTime] = ManualError.exitOrder;
  }

  // BR-22: LONG stop < entry < take; SHORT take < entry < stop.
  if (entry != null && !errors.containsKey(ManualField.entryPrice)) {
    final long = draft.direction == PlanDirection.long;
    final at = Decimal.parse(entry);
    if (stop != null && !errors.containsKey(ManualField.stopLoss)) {
      final below = Decimal.parse(stop) < at;
      if (below != long) errors[ManualField.stopLoss] = ManualError.side;
    }
    if (take != null && !errors.containsKey(ManualField.takeProfit)) {
      final below = Decimal.parse(take) < at;
      if (below == long) errors[ManualField.takeProfit] = ManualError.side;
    }
  }

  if (errors.isNotEmpty) return ManualRefused(errors);
  String? text(String value) => value.trim().isEmpty ? null : value;
  return ManualChecked(
    ManualTradeInput(
      pairId: pairId!,
      market: draft.market,
      direction: draft.direction,
      leverage: futures ? leverage : null,
      entryPrice: entry!,
      quantity: quantity!,
      entryTime: entryAt!,
      stopLoss: stop,
      takeProfit: take,
      exitPrice: exit,
      exitTime: exitAt,
      feeAmount: fee.isEmpty ? null : fee,
      fundingFeeAmount: futures && funding.isNotEmpty ? funding : null,
      strategyId: draft.strategyId,
      setupDescription: text(draft.setupDescription),
      lessonsLearned: text(draft.lessonsLearned),
      mistakes: text(draft.mistakes),
    ),
  );
}

/// A server field error (MSG01, MSG15, MSG16) as the form's reason.
ManualError serverManualError(ManualField field, String messageCode) {
  if (messageCode == 'MSG01') return ManualError.required;
  if (messageCode == 'MSG16') {
    return field == ManualField.direction
        ? ManualError.spotShort
        : ManualError.side;
  }
  return switch (field) {
    ManualField.pairId || ManualField.strategyId => ManualError.unknown,
    ManualField.entryTime => ManualError.future,
    ManualField.exitTime => ManualError.exitOrder,
    ManualField.leverage => ManualError.leverage,
    _ => ManualError.range,
  };
}
