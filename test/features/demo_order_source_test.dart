import 'package:cryptopilot_mobile/features/journal/domain/journal.dart';
import 'package:cryptopilot_mobile/features/paper/domain/futures_history.dart';
import 'package:cryptopilot_mobile/features/paper/domain/paper.dart';
import 'package:flutter_test/flutter_test.dart';

/// Backend #120 (`e14ed398`, on develop `78e1ee01`): a journal record of a
/// paper order placed directly is DEMO_ORDER, and a wallet reset writes a
/// RESET ledger line and Futures income. The journal list failed as a whole
/// on the first DEMO_ORDER record (Report 6 screenshot 07d).
Map<String, Object?> _journal(String source) => {
  'id': 'j9',
  'planId': null,
  'strategyId': null,
  'strategyName': null,
  'pairId': 'pair-BTC',
  'market': 'SPOT',
  'direction': 'LONG',
  'source': source,
  'status': 'CLOSED',
  'leverage': null,
  'entryPrice': '59000.00',
  'quantity': '0.01',
  'entryTime': '2026-12-01T02:00:00Z',
  'entryFee': '0.59',
  'stopLoss': null,
  'takeProfit': null,
  'exitPrice': '60000.00',
  'exitTime': '2026-12-02T02:00:00Z',
  'closeReason': 'MANUAL',
  'realizedPnl': '10.00',
  'feeAmount': '1.19',
  'fundingFeeAmount': null,
  'netPnl': '8.81',
  'provisional': false,
};

void main() {
  test('a DEMO_ORDER journal record decodes, alone and in a page', () {
    expect(
      decodeJournalEntry(_journal('DEMO_ORDER')).source,
      TradeSource.demoOrder,
    );
    final page = decodeJournalPage({
      'items': [_journal('SIMULATED'), _journal('DEMO_ORDER')],
      'page': 1,
      'pageSize': 20,
      'total': 2,
    });
    expect(page.items.map((e) => e.source), [
      TradeSource.simulated,
      TradeSource.demoOrder,
    ]);
    // A value still unknown is refused, as before.
    expect(
      () => decodeJournalEntry(_journal('COPY')),
      throwsA(isA<Exception>()),
    );
  });

  test('a RESET ledger line and RESET Futures income decode', () {
    final line = decodeLedgerEntry({
      'entryId': 'e',
      'wallet': 'SPOT',
      'asset': 'USDT',
      'type': 'RESET',
      'amount': '6365.33',
      'balanceAfter': '10000',
      'refType': 'RESET',
      'refId': 'r-1',
      'createdAt': '2026-12-01T02:00:00Z',
    });
    expect(line.type, LedgerType.reset);
    expect(IncomeType.decode('RESET'), IncomeType.reset);
  });
}
