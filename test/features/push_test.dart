// T-092 (NSF-15, SRS 3.2.5, 3.4.5): push notifications on Android. The device
// registration against DeviceController `/api/v1/me/devices` and the push
// `data` of PushDispatcher on backend `origin/develop` `0631362b`.
import 'package:cryptopilot_mobile/core/auth/session.dart';
import 'package:cryptopilot_mobile/core/auth/session_controller.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/config/app_config.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/push/firebase_push_messaging.dart';
import 'package:cryptopilot_mobile/core/push/push_messaging.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/features/notifications/application/notifications_controller.dart';
import 'package:cryptopilot_mobile/features/notifications/application/push_controller.dart';
import 'package:cryptopilot_mobile/features/notifications/data/device_api.dart';
import 'package:cryptopilot_mobile/features/notifications/domain/notification.dart';
import 'package:cryptopilot_mobile/features/notifications/presentation/notification_bell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/contract.dart';
import '../support/fakes.dart';
import '../support/push_fakes.dart';
import '../support/realtime_fakes.dart';

/// `PushDispatcher.push` data of a plan notification.
const planPush = {
  'notificationId': 'n2',
  'type': 'PLAN',
  'referenceType': 'PLAN',
  'referenceId': 'plan-7',
};

/// `PushDispatcher.pushAlert` data: no in-app notification id.
const alertPush = {
  'type': 'ALERT',
  'referenceType': 'ALERT',
  'referenceId': 'alert-3',
};

void main() {
  group('DeviceController /me/devices', () {
    late Contract c;

    setUp(() => c = Contract());

    test('registers the Android token and keeps the device key', () async {
      final api = DioDeviceApi(c.dio);
      String? key;
      expectRequest(
        await c.sent(
          () async => key = await api.register('fcm-1'),
          status: 201,
          body: {'deviceId': 'd-1', 'platform': 'ANDROID', 'active': true},
        ),
        'POST',
        'me/devices',
        data: {'fcmToken': 'fcm-1', 'platform': 'ANDROID'},
      );
      expect(key, 'd-1');
    });

    test('a body without the device key is refused', () async {
      await c.rejected(
        () => DioDeviceApi(c.dio).register('fcm-1'),
        body: {'platform': 'ANDROID', 'active': true},
      );
    });

    test('an invalid token keeps the server\'s MSG01', () async {
      await c.refused(
        () => DioDeviceApi(c.dio).register('x'),
        status: 400,
        code: 'VALIDATION_FAILED',
        messageCode: 'MSG01',
      );
    });
  });

  group('the push data and where a tap opens', () {
    test('a plan push opens the plan and names its notification', () {
      final tap = decodePushTap(planPush)!;
      expect(tap.notificationId, 'n2');
      expect(tap.type, NotificationType.plan);
      expect((tap.target! as AppScreen).location, '/plan/plan-7');
    });

    test('an alert push opens the alert list, with nothing to mark', () {
      final tap = decodePushTap(alertPush)!;
      expect(tap.notificationId, isNull);
      expect((tap.target! as AppScreen).location, '/alerts');
    });

    test('a Futures demo order opens the Futures side of the Trade tab', () {
      final target =
          decodePushTap({
                'notificationId': 'n9',
                'type': 'FUTURES',
                'referenceType': 'PAPER_ORDER',
                'referenceId': 'o-1',
              })!.target!
              as AppScreen;
      expect(target.location, '/trade?market=futures');
      expect(target.tab, isTrue);
    });

    test('the same targets as SCR-15 for every reference', () {
      for (final reference in NotificationReference.values) {
        for (final type in NotificationType.values) {
          final tap = decodePushTap({
            'type': type.wire,
            'referenceType': reference.wire,
            'referenceId': 'r-1',
          })!;
          final row = AppNotification(
            id: 'n',
            type: type,
            title: 't',
            content: 'c',
            read: false,
            createdAt: now,
            referenceType: reference,
            referenceId: 'r-1',
          );
          expect(
            _describe(tap.target),
            _describe(targetOf(row)),
            reason: '${type.wire} ${reference.wire}',
          );
        }
      }
    });

    test('an unknown reference opens nothing; empty values read as none', () {
      final tap = decodePushTap({
        'notificationId': '',
        'type': 'SYSTEM',
        'referenceType': 'SOMETHING_NEW',
        'referenceId': '',
      })!;
      expect(tap.notificationId, isNull);
      expect(tap.referenceId, isNull);
      expect(tap.target, isNull);
    });

    test('a message without a type is not one of the backend\'s', () {
      expect(decodePushTap({'referenceType': 'PLAN'}), isNull);
      expect(decodePushTap({'type': ''}), isNull);
    });
  });

  group('Firebase settings from the build (D-167)', () {
    test('push stays off unless all four values are given', () {
      expect(
        FirebaseSettings.of(
          apiKey: 'k',
          appId: 'a',
          senderId: ' ',
          projectId: 'p',
        ),
        isNull,
      );
      final settings = FirebaseSettings.of(
        apiKey: 'k',
        appId: '1:5:android:x',
        senderId: '5',
        projectId: 'cryptopilot-e71f6',
      )!;
      expect(settings.projectId, 'cryptopilot-e71f6');
    });

    test('a build without them, as the tests run, has no push service', () {
      expect(AppConfig.fromEnvironment().firebase, isNull);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(pushMessagingProvider).enabled, isFalse);
    });
  });

  group('PushController', () {
    late MemoryTokenStore store;
    late FakeAuthTokenApi tokens;
    late FakePushMessaging push;
    late FakeDeviceApi devices;
    late FakeNotificationApi notifications;
    late ProviderContainer container;

    Future<void> start({
      UserRole role = UserRole.trader,
      bool stored = true,
      bool enabled = true,
    }) async {
      if (stored) store.stored = storedFor('saved', role: role);
      tokens.onRefresh = (_) async => sessionFor('rotated', role: role);
      container = ProviderContainer(
        overrides: [
          ...baseOverrides(
            store: store,
            tokens: tokens,
            notifications: notifications,
          ),
          deviceApiProvider.overrideWithValue(devices),
          if (enabled) pushMessagingProvider.overrideWithValue(push),
        ],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      container
        ..listen(sessionControllerProvider, (_, _) {})
        ..listen(pushControllerProvider, (_, _) {})
        ..listen(unreadCountProvider, (_, _) {});
      await settle();
    }

    String? registered() => container.read(pushTokenProvider);
    SessionController session() =>
        container.read(sessionControllerProvider.notifier);

    setUp(() {
      store = MemoryTokenStore();
      tokens = FakeAuthTokenApi();
      push = FakePushMessaging();
      devices = FakeDeviceApi();
      notifications = FakeNotificationApi();
    });

    test('a signed-in Trader is asked once and the token registered', () async {
      await start();

      expect(push.permissionRequests, 1);
      expect(devices.registered, ['fcm-1']);
      expect(registered(), 'fcm-1');
    });

    test('a token refresh of the session does not register again', () async {
      await start();
      await session().refresh();
      await settle();

      expect(devices.registered, ['fcm-1']);
    });

    test('a refused permission registers nothing', () async {
      push.allowed = false;
      await start();

      expect(devices.registered, isEmpty);
      expect(registered(), isNull);
    });

    test('the administrator is never asked (admin stays on the web)', () async {
      await start(role: UserRole.admin);

      expect(push.permissionRequests, 0);
      expect(devices.registered, isEmpty);
    });

    test('a build without push does nothing', () async {
      await start(enabled: false);

      expect(push.permissionRequests, 0);
      expect(devices.registered, isEmpty);
      expect(container.read(pushControllerProvider), isNull);
    });

    test('a failed registration or push service stays quiet', () async {
      devices.error = networkDown;
      await start();
      expect(devices.registered, ['fcm-1']);
      expect(registered(), isNull);

      push.permissionError = Exception('no Google Play services');
      await session().signOut();
      await session().signIn(sessionFor('again'));
      await settle();
      expect(devices.registered, ['fcm-1']);
    });

    test('a new token replaces the registered one', () async {
      await start();
      push.refreshes.add('fcm-2');
      await settle();

      expect(devices.registered, ['fcm-1', 'fcm-2']);
      expect(registered(), 'fcm-2');
    });

    test('a new token is not registered while signed out', () async {
      await start(stored: false);
      push.refreshes.add('fcm-2');
      await settle();

      expect(devices.registered, isEmpty);
    });

    test('signing out sends the token; the next sign-in registers', () async {
      await start();
      await session().signOut();
      await settle();

      expect(tokens.logoutFcmTokens, ['fcm-1']);
      expect(registered(), isNull);

      await session().signIn(sessionFor('next'));
      await settle();
      expect(devices.registered, ['fcm-1', 'fcm-1']);
      expect(registered(), 'fcm-1');
    });

    test('without push the sign-out sends no token', () async {
      await start(enabled: false);
      await session().signOut();

      expect(tokens.logoutFcmTokens, [null]);
    });

    test('the tap that launched the app waits to be opened once', () async {
      push.launch = planPush;
      await start();

      final controller = container.read(pushControllerProvider.notifier);
      expect(container.read(pushControllerProvider)?.referenceId, 'plan-7');
      expect(controller.consume()?.notificationId, 'n2');
      expect(controller.consume(), isNull);
    });

    test('a tap in the background becomes the tap to open', () async {
      await start();
      push.tapped
        ..add({'foreign': 'message'})
        ..add(alertPush);
      await settle();

      expect(
        container.read(pushControllerProvider)?.type,
        NotificationType.alert,
      );
    });

    test('marking read updates the bell and a loaded list', () async {
      await start();
      container.listen(notificationsControllerProvider, (_, _) {});
      await settle();
      expect(container.read(unreadCountProvider), 2);

      await container.read(pushControllerProvider.notifier).markRead('n2');
      await settle();

      expect(notifications.calls, contains('read n2'));
      expect(container.read(unreadCountProvider), 1);
      final row = container
          .read(notificationsControllerProvider)
          .items!
          .firstWhere((n) => n.id == 'n2');
      expect(row.read, isTrue);
    });

    test('a notification already gone is left alone (MSG41)', () async {
      notifications.readError = networkDown;
      await start();

      await container.read(pushControllerProvider.notifier).markRead('n2');
      expect(container.read(unreadCountProvider), 2);
    });
  });

  group('opening a tapped push from the tabs', () {
    late FakePushMessaging push;
    late FakeNotificationApi api;

    Future<void> pump(WidgetTester tester) async {
      api = FakeNotificationApi();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const NotificationBanner(child: Scaffold(body: Text('HOME'))),
          ),
          GoRoute(
            path: '/alerts',
            builder: (_, _) => const Scaffold(body: Text('ALERTS PAGE')),
          ),
          GoRoute(
            path: '/plan/:id',
            builder: (_, state) =>
                Scaffold(body: Text('PLAN PAGE ${state.pathParameters['id']}')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...baseOverrides(
              store: MemoryTokenStore(storedFor('saved')),
              tokens: FakeAuthTokenApi(),
              transport: FakeTransport(),
              notifications: api,
            ),
            deviceApiProvider.overrideWithValue(FakeDeviceApi()),
            pushMessagingProvider.overrideWithValue(push),
          ],
          retry: (_, _) => null,
          child: MaterialApp.router(
            routerConfig: router,
            theme: appTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump();
      }
    }

    setUp(() => push = FakePushMessaging());

    testWidgets('the launch tap opens the plan and marks it read', (
      tester,
    ) async {
      push.launch = planPush;
      await pump(tester);
      await tester.pumpAndSettle();

      expect(find.text('PLAN PAGE plan-7'), findsOneWidget);
      expect(api.calls, contains('read n2'));
    });

    testWidgets('a background tap opens the alert list', (tester) async {
      await pump(tester);
      expect(find.text('HOME'), findsOneWidget);

      push.tapped.add(alertPush);
      for (var i = 0; i < 4; i++) {
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('ALERTS PAGE'), findsOneWidget);
      expect(api.calls.where((c) => c.startsWith('read ')), isEmpty);
    });
  });
}

String? _describe(NotificationTarget? target) => switch (target) {
  AppScreen(:final location, :final tab) => 'app $location $tab',
  WebPage(:final path) => 'web $path',
  null => null,
};
