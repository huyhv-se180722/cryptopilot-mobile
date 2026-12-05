// T-154 (D-165): the requests of `DioPaperApi` against the backend
// controllers on `origin/develop` `759588a6` (PaperAccountController,
// PaperOrderController, PaperPnlController under `/api/v1/paper`).
import 'package:cryptopilot_mobile/features/paper/data/paper_api.dart';
import 'package:cryptopilot_mobile/features/paper/domain/paper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

void main() {
  late Contract c;
  late DioPaperApi api;
  const emptyPage = {'items': <Object?>[], 'page': 1, 'total': 0};
  const emptyList = {'listId': 'l1', 'orders': <Object?>[]};
  final from = DateTime.utc(2026, 11, 1);
  final to = DateTime.utc(2026, 11, 30);

  setUp(() {
    c = Contract();
    api = DioPaperApi(c.dio);
  });

  group('account and wallets', () {
    test('open the demo account, read a wallet', () async {
      expectRequest(await c.rejected(api.openAccount), 'POST', 'paper/account');
      expectRequest(
        await c.rejected(() => api.wallet(PaperWallet.futures)),
        'GET',
        'paper/wallets/FUTURES',
      );
    });

    test('a transfer is USDT with its idempotency key', () async {
      expectRequest(
        await c.rejected(
          () => api.transfer(
            from: PaperWallet.spot,
            amount: '100.00',
            clientTransferId: 'k1',
          ),
        ),
        'POST',
        'paper/transfers',
        data: {
          'asset': 'USDT',
          'from': 'SPOT',
          'amount': '100.00',
          'clientTransferId': 'k1',
        },
      );
      expectRequest(
        await c.sent(() => api.transfers(page: 2), body: emptyPage),
        'GET',
        'paper/transfers',
        query: {'page': 2, 'pageSize': 20},
      );
    });

    test('the ledger filters by wallet, type and UTC range', () async {
      expectRequest(
        await c.sent(
          () => api.ledger(
            wallet: PaperWallet.spot,
            type: LedgerType.fee,
            from: from,
            to: to,
            pageSize: 50,
          ),
          body: emptyPage,
        ),
        'GET',
        'paper/ledger',
        query: {
          'wallet': 'SPOT',
          'type': 'FEE',
          'from': '2026-11-01T00:00:00.000Z',
          'to': '2026-11-30T00:00:00.000Z',
          'page': 1,
          'pageSize': 50,
        },
      );
      await c.rejected(api.ledger, body: const []);
    });
  });

  group('orders', () {
    const limit = SpotOrderRequest(
      pairId: 'p1',
      side: OrderSide.buy,
      type: SpotOrderType.limit,
      price: '76000',
      quantity: '0.01',
      clientOrderId: 'k2',
    );

    test('a new order, a list (OCO) and an OTO', () async {
      expectRequest(
        await c.rejected(() => api.placeOrder(limit)),
        'POST',
        'paper/orders',
        data: limit.toJson(),
      );
      const oco = SpotOrderListRequest(
        pairId: 'p1',
        side: OrderSide.sell,
        quantity: '0.01',
        takeProfitPrice: '80000',
        stopPrice: '70000',
        stopLimitPrice: '69900',
        listClientOrderId: 'k3',
      );
      expectRequest(
        await c.sent(() => api.placeOrderList(oco), body: emptyList),
        'POST',
        'paper/order-lists',
        data: oco.toJson(),
      );
      const oto = SpotOtoRequest(
        pairId: 'p1',
        working: SpotLeg(
          side: OrderSide.buy,
          type: SpotOrderType.limit,
          quantity: '0.01',
          price: '75000',
        ),
        pending: SpotLeg(
          side: OrderSide.sell,
          type: SpotOrderType.limit,
          quantity: '0.01',
          price: '80000',
        ),
        listClientOrderId: 'k4',
      );
      expectRequest(
        await c.sent(() => api.placeOto(oto), body: emptyList),
        'POST',
        'paper/order-lists',
        data: oto.toJson(),
      );
    });

    test('cancel one, a list, or every open order of a pair', () async {
      expectRequest(
        await c.rejected(() => api.cancelOrder('o1')),
        'POST',
        'paper/orders/o1/cancel',
      );
      expectRequest(
        await c.sent(() => api.cancelOrderList('l1'), body: emptyList),
        'POST',
        'paper/order-lists/l1/cancel',
      );
      expectRequest(
        await c.sent(() => api.cancelAll('p1')),
        'DELETE',
        'paper/orders/open',
        query: {'pairId': 'p1'},
      );
    });

    test('open orders, order history and fills', () async {
      expectRequest(
        await c.sent(() => api.openOrders(pairId: 'p1')),
        'GET',
        'paper/orders/open',
        query: {'pairId': 'p1'},
      );
      expectRequest(await c.sent(api.openOrders), 'GET', 'paper/orders/open');
      expectRequest(
        await c.sent(
          () => api.orders(
            pairId: 'p1',
            status: OrderStatus.partiallyFilled,
            from: from,
            to: to,
          ),
          body: emptyPage,
        ),
        'GET',
        'paper/orders',
        query: {
          'pairId': 'p1',
          'status': 'PARTIALLY_FILLED',
          'from': '2026-11-01T00:00:00.000Z',
          'to': '2026-11-30T00:00:00.000Z',
          'page': 1,
          'pageSize': 20,
        },
      );
      expectRequest(
        await c.sent(() => api.fills(page: 3), body: emptyPage),
        'GET',
        'paper/fills',
        query: {'page': 3, 'pageSize': 20},
      );
    });

    test('a refused order keeps its code and MSG', () async {
      await c.refused(
        () => api.placeOrder(limit),
        status: 400,
        code: 'PAPER_INSUFFICIENT_BALANCE',
        messageCode: 'MSG01',
      );
    });
  });

  group('results', () {
    test('equity by days and Spot PnL', () async {
      expectRequest(
        await c.rejected(() => api.equity(days: 30)),
        'GET',
        'paper/equity',
        query: {'days': 30},
      );
      expectRequest(await c.rejected(api.spotPnl), 'GET', 'paper/spot/pnl');
    });
  });
}
