// T-154 (D-165): the requests of `DioFuturesApi` against the backend
// controllers on `origin/develop` `759588a6` (FuturesAccountController,
// FuturesAlgoController, FuturesCalculatorController, FuturesConfigController,
// FuturesOrderController, FuturesPositionController under
// `/api/v1/paper/futures`).
import 'package:cryptopilot_mobile/features/paper/data/futures_api.dart';
import 'package:cryptopilot_mobile/features/paper/domain/futures.dart';
import 'package:cryptopilot_mobile/features/paper/domain/futures_calculator.dart';
import 'package:cryptopilot_mobile/features/paper/domain/futures_history.dart';
import 'package:cryptopilot_mobile/features/paper/domain/paper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

void main() {
  late Contract c;
  late DioFuturesApi api;
  final from = DateTime.utc(2026, 11, 1);
  final to = DateTime.utc(2026, 11, 30);
  const range = {
    'startTime': '2026-11-01T00:00:00.000Z',
    'endTime': '2026-11-30T00:00:00.000Z',
    'limit': 50,
  };

  setUp(() {
    c = Contract();
    api = DioFuturesApi(c.dio);
  });

  group('reads', () {
    test(
      'account, positions, open orders and open conditional orders',
      () async {
        expectRequest(
          await c.rejected(api.account),
          'GET',
          'paper/futures/account',
        );
        expectRequest(
          await c.sent(() => api.positions(symbol: 'BTCUSDT')),
          'GET',
          'paper/futures/positionRisk',
          query: {'symbol': 'BTCUSDT'},
        );
        expectRequest(
          await c.sent(api.positions),
          'GET',
          'paper/futures/positionRisk',
        );
        expectRequest(
          await c.sent(() => api.openOrders(symbol: 'ETHUSDT')),
          'GET',
          'paper/futures/openOrders',
          query: {'symbol': 'ETHUSDT'},
        );
        expectRequest(
          await c.sent(api.openAlgoOrders),
          'GET',
          'paper/futures/openAlgoOrders',
        );
      },
    );

    test(
      'symbol config and leverage bracket read a list or one object',
      () async {
        expectRequest(
          await c.rejected(() => api.symbolConfig('BTCUSDT'), body: const []),
          'GET',
          'paper/futures/symbolConfig',
          query: {'symbol': 'BTCUSDT'},
        );
        expectRequest(
          await c.sent(
            () => api.maxLeverage('BTCUSDT'),
            body: [
              {
                'symbol': 'BTCUSDT',
                'brackets': [
                  {'initialLeverage': 125},
                  {'initialLeverage': 50},
                ],
              },
            ],
          ),
          'GET',
          'paper/futures/leverageBracket',
          query: {'symbol': 'BTCUSDT'},
        );
        c.adapter.answers.add((
          200,
          {
            'brackets': [
              {'initialLeverage': 20},
            ],
          },
        ));
        expect(await api.maxLeverage('ETHUSDT'), 20);
        await c.rejected(() => api.maxLeverage('ETHUSDT'));
      },
    );

    test('position mode reads dualSidePosition', () async {
      c.adapter.answers.add((200, {'dualSidePosition': true}));
      expect(await api.positionMode(), isTrue);
      expectRequest(
        c.adapter.requests.last,
        'GET',
        'paper/futures/positionSide/dual',
      );
      await c.rejected(api.positionMode);
    });

    test('history lists carry symbol, type and the UTC range', () async {
      expectRequest(
        await c.sent(
          () => api.income(
            symbol: 'BTCUSDT',
            type: IncomeType.fundingFee,
            from: from,
            to: to,
            limit: 50,
          ),
        ),
        'GET',
        'paper/futures/income',
        query: {'symbol': 'BTCUSDT', 'incomeType': 'FUNDING_FEE', ...range},
      );
      expectRequest(await c.sent(api.income), 'GET', 'paper/futures/income');
      expectRequest(
        await c.sent(() => api.positionHistory(from: from, to: to, limit: 50)),
        'GET',
        'paper/futures/positionHistory',
        query: range,
      );
      expectRequest(
        await c.sent(() => api.allOrders('BTCUSDT', limit: 20)),
        'GET',
        'paper/futures/allOrders',
        query: {'symbol': 'BTCUSDT', 'limit': 20},
      );
      expectRequest(
        await c.sent(
          () => api.userTrades('BTCUSDT', from: from, to: to, limit: 50),
        ),
        'GET',
        'paper/futures/userTrades',
        query: {'symbol': 'BTCUSDT', ...range},
      );
      expectRequest(
        await c.sent(() => api.allAlgoOrders('BTCUSDT')),
        'GET',
        'paper/futures/allAlgoOrders',
        query: {'symbol': 'BTCUSDT'},
      );
      expectRequest(
        await c.sent(() => api.forceOrders(symbol: 'BTCUSDT')),
        'GET',
        'paper/futures/forceOrders',
        query: {'symbol': 'BTCUSDT'},
      );
    });

    test('margin history: type 1 added, 2 removed, none for both', () async {
      expectRequest(
        await c.sent(() => api.marginHistory('BTCUSDT', added: true)),
        'GET',
        'paper/futures/positionMargin/history',
        query: {'symbol': 'BTCUSDT', 'type': 1},
      );
      expectRequest(
        await c.sent(() => api.marginHistory('BTCUSDT', added: false)),
        'GET',
        'paper/futures/positionMargin/history',
        query: {'symbol': 'BTCUSDT', 'type': 2},
      );
      expectRequest(
        await c.sent(() => api.marginHistory('BTCUSDT')),
        'GET',
        'paper/futures/positionMargin/history',
        query: {'symbol': 'BTCUSDT'},
      );
    });
  });

  group('settings', () {
    test('leverage, margin type and position mode', () async {
      expectRequest(
        await c.sent(() => api.setLeverage('BTCUSDT', 20), body: null),
        'POST',
        'paper/futures/leverage',
        data: {'symbol': 'BTCUSDT', 'leverage': 20},
      );
      expectRequest(
        await c.sent(
          () => api.setMarginType('BTCUSDT', MarginType.isolated),
          body: null,
        ),
        'POST',
        'paper/futures/marginType',
        data: {'symbol': 'BTCUSDT', 'marginType': 'ISOLATED'},
      );
      expectRequest(
        await c.sent(
          () => api.setPositionMode(hedge: true),
          body: {'dualSidePosition': true},
        ),
        'POST',
        'paper/futures/positionSide/dual',
        data: {'dualSidePosition': true},
      );
    });
  });

  group('orders', () {
    const order = FuturesOrderRequest(
      symbol: 'BTCUSDT',
      side: OrderSide.buy,
      type: 'LIMIT',
      quantity: '0.010',
      price: '75000.0',
      clientOrderId: 'k1',
    );

    test('warnings and a new order send the same body', () async {
      expectRequest(
        await c.sent(
          () => api.warnings(order),
          body: {'warnings': <Object?>[]},
        ),
        'POST',
        'paper/futures/order/warnings',
        data: order.toJson(),
      );
      expectRequest(
        await c.rejected(() => api.placeOrder(order)),
        'POST',
        'paper/futures/order',
        data: order.toJson(),
      );
    });

    test('amend is a PUT of the open order', () async {
      const amend = FuturesAmendRequest(
        symbol: 'BTCUSDT',
        orderId: '42',
        side: OrderSide.buy,
        quantity: '0.020',
        price: '74000.0',
      );
      expectRequest(
        await c.rejected(() => api.amendOrder(amend)),
        'PUT',
        'paper/futures/order',
        data: amend.toJson(),
      );
    });

    test('a conditional order and its cancel', () async {
      const algo = AlgoOrderRequest(
        symbol: 'BTCUSDT',
        side: OrderSide.sell,
        type: 'STOP_MARKET',
        triggerPrice: '72000.0',
        working: WorkingType.mark,
        closePosition: true,
        clientAlgoId: 'k2',
      );
      expectRequest(
        await c.rejected(() => api.placeAlgoOrder(algo)),
        'POST',
        'paper/futures/algoOrder',
        data: algo.toJson(),
      );
      expectRequest(
        await c.sent(() => api.cancelAlgoOrder('BTCUSDT', '7'), body: null),
        'DELETE',
        'paper/futures/algoOrder',
        query: {'symbol': 'BTCUSDT', 'algoId': '7'},
      );
    });

    test('cancel one and cancel all', () async {
      expectRequest(
        await c.sent(() => api.cancelOrder('BTCUSDT', '42'), body: null),
        'DELETE',
        'paper/futures/order',
        query: {'symbol': 'BTCUSDT', 'orderId': '42'},
      );
      expectRequest(
        await c.sent(() => api.cancelAll('BTCUSDT'), body: null),
        'DELETE',
        'paper/futures/allOpenOrders',
        query: {'symbol': 'BTCUSDT'},
      );
    });

    test('a refused order keeps its code and MSG', () async {
      await c.refused(
        () => api.placeOrder(order),
        status: 400,
        code: 'PAPER_INSUFFICIENT_MARGIN',
        messageCode: 'MSG01',
      );
    });
  });

  group('positions', () {
    test('close at market or limit, close all', () async {
      expectRequest(
        await c.sent(
          () => api.closePosition(
            symbol: 'BTCUSDT',
            side: PositionSide.both,
            percent: 50,
          ),
          body: null,
        ),
        'POST',
        'paper/futures/closePosition',
        data: {
          'symbol': 'BTCUSDT',
          'type': 'MARKET',
          'percent': 50,
          'positionSide': 'BOTH',
        },
      );
      expectRequest(
        await c.sent(
          () => api.closePosition(
            symbol: 'BTCUSDT',
            side: PositionSide.long,
            percent: 100,
            price: '80000.0',
          ),
          body: null,
        ),
        'POST',
        'paper/futures/closePosition',
        data: {
          'symbol': 'BTCUSDT',
          'type': 'LIMIT',
          'price': '80000.0',
          'percent': 100,
          'positionSide': 'LONG',
        },
      );
      expectRequest(
        await c.sent(api.closeAll, body: null),
        'POST',
        'paper/futures/closePosition',
        data: {'type': 'MARKET'},
      );
    });

    test('margin: type 1 adds, 2 removes', () async {
      expectRequest(
        await c.sent(
          () => api.changeMargin(
            symbol: 'BTCUSDT',
            side: PositionSide.short,
            amount: '25.00',
            add: false,
          ),
          body: null,
        ),
        'POST',
        'paper/futures/positionMargin',
        data: {
          'symbol': 'BTCUSDT',
          'positionSide': 'SHORT',
          'amount': '25.00',
          'type': 2,
        },
      );
    });
  });

  group('calculator', () {
    test('each tab posts to its own path', () async {
      const pnl = CalcRequest(
        tab: CalcTab.pnl,
        symbol: 'BTCUSDT',
        long: true,
        leverage: 10,
        entryPrice: '76000',
        exitPrice: '77000',
        quantity: '0.01',
      );
      expectRequest(
        await c.sent(
          () => api.calculate(pnl),
          body: {'pnl': '10.00', 'roe': '13.16'},
        ),
        'POST',
        'paper/futures/calculator/pnl',
        data: pnl.toJson(),
      );
      const liquidation = CalcRequest(
        tab: CalcTab.liquidation,
        symbol: 'BTCUSDT',
        leverage: 10,
        entryPrice: '76000',
        quantity: '0.01',
        marginType: MarginType.isolated,
      );
      expectRequest(
        (await c.sent(
          () => api.calculate(liquidation),
          body: {'liquidationPrice': '68500.00'},
        )),
        'POST',
        'paper/futures/calculator/liquidation',
        data: liquidation.toJson(),
      );
    });

    test('max open', () async {
      const request = MaxOpenRequest(
        symbol: 'BTCUSDT',
        long: false,
        leverage: 20,
        entryPrice: '75000.00',
        walletBalance: '4900.00',
      );
      expectRequest(
        await c.rejected(() => api.maxOpen(request), body: const []),
        'POST',
        'paper/futures/calculator/maxOpen',
        data: request.toJson(),
      );
    });
  });
}
