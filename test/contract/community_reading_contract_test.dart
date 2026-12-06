// T-161: the requests of the Topics and Articles pages against
// PostController on backend `origin/develop` `0631362b`:
// `GET /posts/trending-coins?limit=` (`CoinDiscussionResponse`, public) and
// `GET /posts/pinned?category=&page=&pageSize=` (D-99, public), and the
// decoder of `CoinDiscussionResponse`.
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/features/community/data/community_api.dart';
import 'package:cryptopilot_mobile/features/community/domain/community.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

Map<String, Object?> _coin({
  Object? symbol = 'BTC',
  Object? postsLastDay = 12,
  Object? lastPostAt = '2026-12-06T02:15:00Z',
}) => {
  'symbol': symbol,
  'name': 'Bitcoin',
  'postsLastDay': postsLastDay,
  'postsLastWeek': 40,
  'totalPosts': 310,
  'lastPostAt': lastPostAt,
};

void main() {
  late Contract c;

  setUp(() => c = Contract());

  group('requests', () {
    test('Topics reads at most 20 trending coins', () async {
      final api = DioCommunityApi(c.dio);
      expectRequest(
        await c.sent(
          api.trendingCoins,
          body: [
            _coin(),
            _coin(symbol: 'ETH', lastPostAt: null),
          ],
        ),
        'GET',
        'posts/trending-coins',
        query: {'limit': 20},
      );
    });

    test('Articles sends the category and the page; All sends none', () async {
      final api = DioCommunityApi(c.dio);
      const page = {
        'items': <Object?>[],
        'page': 2,
        'pageSize': 20,
        'total': 21,
      };
      expectRequest(
        await c.sent(
          () => api.pinned(
            category: OfficialCategory.platformUpdate,
            page: 2,
            pageSize: 20,
          ),
          body: page,
        ),
        'GET',
        'posts/pinned',
        query: {'category': 'PLATFORM_UPDATE', 'page': 2, 'pageSize': 20},
      );
      expectRequest(
        await c.rejected(() => api.pinned(pageSize: 20)),
        'GET',
        'posts/pinned',
        query: {'page': 1, 'pageSize': 20},
      );
      await c.refused(
        () => api.pinned(category: OfficialCategory.education),
        status: 400,
        code: 'VALIDATION_FAILED',
        messageCode: 'MSG15',
      );
    });
  });

  group('decoders', () {
    test('a trending coin with and without a latest post', () {
      final coins = decodeTrendingCoins([
        _coin(),
        _coin(symbol: 'ETH', lastPostAt: null),
      ]);
      expect(coins.map((c) => c.symbol), ['BTC', 'ETH']);
      expect(coins.first.name, 'Bitcoin');
      expect(coins.first.postsLastDay, 12);
      expect(coins.first.postsLastWeek, 40);
      expect(coins.first.totalPosts, 310);
      expect(coins.first.lastPostAt, DateTime.utc(2026, 12, 6, 2, 15));
      expect(coins.last.lastPostAt, isNull);
    });

    test('a bad shape is refused', () {
      expect(
        () => decodeTrendingCoins({'items': <Object?>[]}),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeCoinDiscussion(_coin(symbol: null)),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeCoinDiscussion(_coin(postsLastDay: 1.5)),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeCoinDiscussion(_coin(lastPostAt: 'yesterday')),
        throwsA(isA<DecodeException>()),
      );
    });
  });
}
