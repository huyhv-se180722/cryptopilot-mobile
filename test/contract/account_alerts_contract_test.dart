// T-154 (D-165): the requests of the smaller Dio adapters against the
// backend controllers on `origin/develop` `759588a6`: AuthController
// `/api/v1/auth`, AlertController `/api/v1/alerts`, WatchlistController
// `/api/v1/watchlist`, NotificationController `/api/v1/notifications`,
// AnalysisController `/api/v1/analysis`, MarketController (metrics),
// TradingPlanController `/api/v1/plans`, ProfileController `/api/v1/me`,
// NewsController `/api/v1/news`, PerformanceController
// `/api/v1/journal/performance`.
import 'package:cryptopilot_mobile/features/account/data/profile_api.dart';
import 'package:cryptopilot_mobile/features/alerts/data/alert_api.dart';
import 'package:cryptopilot_mobile/features/alerts/domain/alert.dart';
import 'package:cryptopilot_mobile/features/analysis/data/analysis_api.dart';
import 'package:cryptopilot_mobile/features/auth/data/auth_api.dart';
import 'package:cryptopilot_mobile/features/journal/data/performance_api.dart';
import 'package:cryptopilot_mobile/features/market/domain/candle.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/news/data/news_api.dart';
import 'package:cryptopilot_mobile/features/notifications/data/notification_api.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/watchlist/data/watchlist_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

void main() {
  late Contract c;

  setUp(() => c = Contract());

  group('auth', () {
    late DioAuthApi api;

    setUp(() => api = DioAuthApi(c.dio));

    test('login sends remember me; a wrong password keeps MSG03', () async {
      expectRequest(
        await c.rejected(
          () => api.login(
            email: 'trader@example.invalid',
            password: 'secret',
            rememberMe: true,
          ),
        ),
        'POST',
        'auth/login',
        data: {
          'email': 'trader@example.invalid',
          'password': 'secret',
          'rememberMe': true,
        },
      );
      await c.refused(
        () => api.login(
          email: 'trader@example.invalid',
          password: 'wrong',
          rememberMe: false,
        ),
        status: 401,
        code: 'AUTH_INVALID_CREDENTIALS',
        messageCode: 'MSG03',
      );
    });

    test('resend verification, forgot and reset password', () async {
      expectRequest(
        await c.sent(
          () => api.resendVerification('a@example.invalid'),
          body: null,
        ),
        'POST',
        'auth/resend-verification',
        data: {'email': 'a@example.invalid'},
      );
      expectRequest(
        await c.sent(() => api.forgotPassword('a@example.invalid'), body: null),
        'POST',
        'auth/forgot-password',
        data: {'email': 'a@example.invalid'},
      );
      expectRequest(
        await c.sent(
          () => api.resetPassword(
            token: 't',
            newPassword: 'New-pass-1',
            confirmPassword: 'New-pass-1',
          ),
          body: null,
        ),
        'POST',
        'auth/reset-password',
        data: {
          'token': 't',
          'newPassword': 'New-pass-1',
          'confirmPassword': 'New-pass-1',
        },
      );
    });
  });

  group('alerts', () {
    late DioAlertApi api;
    final rule = AlertRule(
      market: Market.spot,
      type: AlertType.price,
      condition: AlertCondition.crossAbove,
      threshold: '68000',
      triggerMode: TriggerMode.once,
      expiresAt: DateTime.utc(2026, 12, 14, 10),
    );

    setUp(() => api = DioAlertApi(c.dio));

    test('list with filters; create, update, pause, resume, delete', () async {
      expectRequest(
        await c.rejected(
          () => api.list(status: AlertStatus.paused, type: AlertType.price),
          body: const [],
        ),
        'GET',
        'alerts',
        query: {'status': 'PAUSED', 'type': 'PRICE', 'page': 1, 'pageSize': 20},
      );
      expectRequest(
        await c.rejected(() => api.create('p1', rule)),
        'POST',
        'alerts',
        data: {'pairId': 'p1', ...encodeRule(rule)},
      );
      expectRequest(
        await c.rejected(() => api.update('a1', rule)),
        'PUT',
        'alerts/a1',
        data: encodeRule(rule),
      );
      expectRequest(
        await c.rejected(() => api.pause('a1')),
        'POST',
        'alerts/a1/pause',
      );
      expectRequest(
        await c.rejected(() => api.resume('a1')),
        'POST',
        'alerts/a1/resume',
      );
      expectRequest(
        await c.sent(() => api.delete('a1'), body: null),
        'DELETE',
        'alerts/a1',
      );
    });

    test('the alert limit keeps MSG27', () async {
      await c.refused(
        () => api.create('p1', rule),
        status: 409,
        code: 'ALERT_LIMIT_REACHED',
        messageCode: 'MSG27',
      );
    });
  });

  group('watchlist', () {
    late DioWatchlistApi api;

    setUp(() => api = DioWatchlistApi(c.dio));

    test('list, add, update only what changed, remove', () async {
      expectRequest(await c.rejected(api.list), 'GET', 'watchlist');
      expectRequest(
        await c.rejected(() => api.add('p1')),
        'POST',
        'watchlist',
        data: {'pairId': 'p1'},
      );
      expectRequest(
        await c.rejected(() => api.update('w1', label: '', sortOrder: 3)),
        'PATCH',
        'watchlist/w1',
        data: {'label': '', 'sortOrder': 3},
      );
      expectRequest(
        await c.sent(() => api.remove('w1'), body: null),
        'DELETE',
        'watchlist/w1',
        query: {'confirm': false},
      );
      expectRequest(
        await c.sent(
          () => api.remove('w1', confirm: true, expectedAlertCount: 2),
          body: null,
        ),
        'DELETE',
        'watchlist/w1',
        query: {'confirm': true, 'expectedAlertCount': 2},
      );
    });

    test(
      'a row with alerts keeps MSG26; already watched keeps MSG45',
      () async {
        await c.refused(
          () => api.remove('w1'),
          status: 400,
          code: 'WATCHLIST_HAS_ALERTS',
          messageCode: 'MSG26',
        );
        await c.refused(
          () => api.add('p1'),
          status: 409,
          code: 'WATCHLIST_DUPLICATE',
          messageCode: 'MSG45',
        );
      },
    );

    test('the setup score reads the Spot analysis', () async {
      expectRequest(
        await c.rejected(() => api.score('BTCUSDT'), body: const []),
        'GET',
        'analysis/spot/BTCUSDT',
      );
    });
  });

  group('notifications', () {
    late DioNotificationApi api;

    setUp(() => api = DioNotificationApi(c.dio));

    test('list, unread count, read one, read all', () async {
      expectRequest(
        await c.rejected(() => api.list(unreadOnly: true), body: const []),
        'GET',
        'notifications',
        query: {'unreadOnly': true, 'page': 1, 'pageSize': 20},
      );
      c.adapter.answers.add((200, {'unread': 4}));
      expect(await api.unreadCount(), 4);
      expectRequest(
        c.adapter.requests.last,
        'GET',
        'notifications/unread-count',
      );
      expectRequest(
        await c.rejected(() => api.markRead('n1')),
        'POST',
        'notifications/n1/read',
      );
      c.adapter.answers.add((200, {'unread': 0}));
      expect(await api.markAllRead(), 0);
      expectRequest(c.adapter.requests.last, 'POST', 'notifications/read-all');
    });
  });

  group('analysis, plans, profile, news, performance', () {
    test(
      'analysis by market and timeframe; Futures metrics from a time',
      () async {
        final api = DioAnalysisApi(c.dio);
        expectRequest(
          await c.rejected(
            () => api.analysis(Market.futures, 'ETHUSDT', Timeframe.d1),
          ),
          'GET',
          'analysis/futures/ETHUSDT',
          query: {'tf': '1d'},
        );
        expectRequest(
          await c.rejected(
            () => api.metrics('ETHUSDT', DateTime.utc(2026, 11, 29)),
            body: const [],
          ),
          'GET',
          'market/futures/ETHUSDT/metrics',
          query: {'from': '2026-11-29T00:00:00.000Z'},
        );
      },
    );

    test('plans by tab', () async {
      expectRequest(
        await c.rejected(
          () => DioPlanApi(c.dio).list(tab: PlanTab.active, page: 2),
          body: const [],
        ),
        'GET',
        'plans',
        query: {'tab': 'ACTIVE', 'page': 2, 'pageSize': 20},
      );
    });

    test('profile and notification preferences', () async {
      final api = DioProfileApi(c.dio);
      expectRequest(await c.rejected(api.profile), 'GET', 'me/profile');
      expectRequest(
        await c.sent(
          () => api.saveNotifications(email: true, push: false),
          body: null,
        ),
        'PUT',
        'me/notification-preferences',
        data: {'email': true, 'push': false},
      );
    });

    test('latest news of a coin', () async {
      expectRequest(
        await c.rejected(
          () => DioNewsApi(c.dio).latest(pageSize: 5, coin: 'BTC'),
          body: const [],
        ),
        'GET',
        'news',
        query: {'page': 1, 'pageSize': 5, 'coin': 'BTC'},
      );
    });

    test('performance summary', () async {
      expectRequest(
        await c.rejected(DioPerformanceApi(c.dio).summary, body: const []),
        'GET',
        'journal/performance/summary',
      );
    });
  });
}
