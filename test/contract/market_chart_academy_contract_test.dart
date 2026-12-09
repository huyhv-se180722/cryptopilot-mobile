// T-154 (D-165): the requests of `DioMarketApi`, `DioChartDrawingApi` and
// `DioAcademyApi` against the backend controllers on `origin/develop`
// `759588a6` (MarketController `/api/v1/market`, ChartLayoutController,
// ChartDrawingController, AcademyController `/api/v1/academy`,
// AcademyProgressController `/api/v1/me/academy/progress`).
import 'package:cryptopilot_mobile/features/academy/data/academy_api.dart';
import 'package:cryptopilot_mobile/features/academy/domain/academy.dart';
import 'package:cryptopilot_mobile/features/chart/data/chart_drawing_api.dart';
import 'package:cryptopilot_mobile/features/chart/domain/drawing.dart';
import 'package:cryptopilot_mobile/features/market/data/market_api.dart';
import 'package:cryptopilot_mobile/features/market/domain/candle.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

void main() {
  late Contract c;

  setUp(() => c = Contract());

  group('market', () {
    late DioMarketApi api;

    setUp(() => api = DioMarketApi(c.dio));

    test('coins and the pairs of a market, 100 a page', () async {
      expectRequest(await c.rejected(api.overview), 'GET', 'market/coins');
      expectRequest(
        await c.sent(
          () => api.pairs(Market.futures),
          body: {'items': <Object?>[]},
        ),
        'GET',
        'market/pairs',
        query: {'market': 'futures', 'pageSize': 100},
      );
      await c.rejected(() => api.pairs(Market.spot), body: {'items': 'x'});
    });

    test('stats, candles, depth and trades of a symbol', () async {
      expectRequest(
        await c.rejected(() => api.stats(Market.spot, 'BTCUSDT')),
        'GET',
        'market/spot/BTCUSDT/stats',
      );
      expectRequest(
        await c.rejected(() => api.stats(Market.futures, 'BTCUSDT')),
        'GET',
        'market/futures/BTCUSDT/stats',
      );
      expectRequest(
        await c.sent(
          () => api.candles(
            Market.spot,
            'ETHUSDT',
            Timeframe.h4,
            limit: 200,
            to: DateTime.utc(2026, 11, 30),
          ),
          body: {'candles': <Object?>[]},
        ),
        'GET',
        'market/spot/ETHUSDT/candles',
        query: {'tf': '4h', 'limit': 200, 'to': '2026-11-30T00:00:00.000Z'},
      );
      expectRequest(
        await c.sent(
          () => api.candles(Market.futures, 'ETHUSDT', Timeframe.m15),
          body: {'candles': <Object?>[]},
        ),
        'GET',
        'market/futures/ETHUSDT/candles',
        query: {'tf': '15m', 'limit': 500},
      );
      expectRequest(
        await c.rejected(() => api.depth(Market.spot, 'BTCUSDT')),
        'GET',
        'market/spot/BTCUSDT/depth',
      );
      expectRequest(
        await c.sent(
          () => api.trades(Market.futures, 'BTCUSDT'),
          body: {'trades': <Object?>[]},
        ),
        'GET',
        'market/futures/BTCUSDT/trades',
        query: {'limit': 50},
      );
    });
  });

  group('chart layouts and drawings', () {
    late DioChartDrawingApi api;
    final change = DrawingChange(
      points: [
        DrawingPoint(time: DateTime.utc(2026, 11, 30, 8), price: '76000.5'),
      ],
      style: const DrawingStyle(),
      text: 'Support',
    );

    setUp(() => api = DioChartDrawingApi(c.dio));

    test('layouts: list, create (or copy), rename, delete', () async {
      expectRequest(
        await c.sent(() => api.layouts('p1')),
        'GET',
        'chart-layouts',
        query: {'pairId': 'p1'},
      );
      expectRequest(
        await c.rejected(() => api.createLayout('p1', copyFrom: 'l0')),
        'POST',
        'chart-layouts',
        data: {'pairId': 'p1', 'copyFrom': 'l0'},
      );
      expectRequest(
        await c.rejected(() => api.renameLayout('l1', 'Swing')),
        'PUT',
        'chart-layouts/l1',
        data: {'name': 'Swing'},
      );
      expectRequest(
        await c.sent(() => api.removeLayout('l1'), body: null),
        'DELETE',
        'chart-layouts/l1',
      );
    });

    test('drawings: list, create, update with its version, delete', () async {
      expectRequest(
        await c.sent(() => api.drawings('l1')),
        'GET',
        'chart-drawings',
        query: {'layoutId': 'l1'},
      );
      expectRequest(
        await c.rejected(
          () => api.create(
            'l1',
            DrawingDraft(type: 'horizontal_line', change: change),
          ),
        ),
        'POST',
        'chart-drawings',
        data: {'layoutId': 'l1', 'type': 'horizontal_line', ...change.toJson()},
      );
      expectRequest(
        await c.rejected(() => api.update('d1', 3, change)),
        'PUT',
        'chart-drawings/d1',
        data: {'version': 3, ...change.toJson()},
      );
      expectRequest(
        await c.sent(() => api.remove('d1'), body: null),
        'DELETE',
        'chart-drawings/d1',
      );
      expectRequest(
        await c.sent(() => api.removeAll('l1'), body: null),
        'DELETE',
        'chart-drawings',
        query: {'layoutId': 'l1'},
      );
    });

    test('a stale version keeps its code and MSG', () async {
      await c.refused(
        () => api.update('d1', 2, change),
        status: 409,
        code: 'CHART_DRAWING_VERSION_CONFLICT',
        messageCode: 'MSG43',
      );
    });
  });

  group('academy', () {
    late DioAcademyApi api;

    setUp(() => api = DioAcademyApi(c.dio));

    test('topics, lessons with filters, one lesson, path and terms', () async {
      expectRequest(await c.sent(api.topics), 'GET', 'academy/topics');
      expectRequest(
        await c.rejected(
          () => api.lessons(
            topic: 'risk',
            level: LessonLevel.beginner,
            query: 'stop loss',
            page: 2,
          ),
        ),
        'GET',
        'academy/articles',
        query: {
          'topic': 'risk',
          'level': 'BEGINNER',
          'q': 'stop loss',
          'page': 2,
          'pageSize': 20,
        },
      );
      expectRequest(
        await c.rejected(() => api.lesson('what is a stop/loss')),
        'GET',
        'academy/articles/what%20is%20a%20stop%2Floss',
      );
      expectRequest(await c.sent(api.path), 'GET', 'academy/path');
      expectRequest(
        await c.sent(() => api.terms(letter: 'B')),
        'GET',
        'academy/terms',
        query: {'letter': 'B'},
      );
    });

    test('progress: read, mark and unmark a lesson', () async {
      expectRequest(
        await c.rejected(api.progress, body: const []),
        'GET',
        'me/academy/progress',
      );
      expectRequest(
        await c.sent(() => api.mark('rsi-basics'), body: null),
        'POST',
        'me/academy/progress/rsi-basics',
      );
      expectRequest(
        await c.sent(() => api.unmark('rsi-basics'), body: null),
        'DELETE',
        'me/academy/progress/rsi-basics',
      );
    });
  });
}
