import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/push/firebase_push_messaging.dart';
import '../../../core/push/push_messaging.dart';
import '../data/device_api.dart';
import '../data/notification_api.dart';
import '../domain/notification.dart';
import 'notifications_controller.dart';

/// Push notifications on this installation (NSF-15, SRS 3.2.5, T-092): while
/// a Trader is signed in it asks to show notifications and registers the
/// device's token (again whenever the token changes); a tapped notification
/// becomes the state, waiting until the shell opens it ([consume]).
///
/// Push is best effort: a refused permission or a failed registration leaves
/// every notification in SCR-15 and on the realtime banner, so nothing here
/// shows an error.
final pushControllerProvider = NotifierProvider<PushController, PushTap?>(
  PushController.new,
);

class PushController extends Notifier<PushTap?> {
  bool _trader = false;

  @override
  PushTap? build() {
    final push = ref.watch(pushMessagingProvider);
    if (!push.enabled) return null;

    ref.listen(
      sessionControllerProvider,
      (_, session) => _follow(push, session),
      fireImmediately: true,
    );
    final refreshes = push.tokenRefreshes.listen((token) {
      // Only a token that was registered is replaced.
      if (_trader && ref.read(pushTokenProvider) != null) {
        unawaited(_register(token));
      }
    }, onError: (Object _) {});
    final taps = push.taps.listen(_tapped, onError: (Object _) {});
    ref.onDispose(() {
      // Not awaited: cancelling only detaches the listeners.
      unawaited(refreshes.cancel());
      unawaited(taps.cancel());
    });
    unawaited(_launchTap(push));
    return null;
  }

  /// The tap to open, handed over once.
  PushTap? consume() {
    final tap = state;
    state = null;
    return tap;
  }

  /// Marks the tapped notification read; the bell and SCR-15 follow.
  Future<void> markRead(String notificationId) async {
    try {
      final read = await ref
          .read(notificationApiProvider)
          .markRead(notificationId);
      if (!ref.mounted) return;
      if (ref.exists(notificationsControllerProvider)) {
        ref.read(notificationsControllerProvider.notifier).showRead(read);
      }
      unawaited(ref.read(unreadCountProvider.notifier).load());
    } on ApiFailure {
      // Already gone (MSG41) or offline: the notification stays unread.
    }
  }

  void _follow(PushMessaging push, SessionState session) {
    // The administrator works on the web (D-166): no pushes to the app.
    final trader = session is SignedIn && session.role == UserRole.trader;
    if (trader == _trader) return;
    _trader = trader;
    if (trader) {
      unawaited(_start(push));
    } else if (session is SignedOut) {
      // The sign-out already sent the token; the next account registers anew.
      ref.read(pushTokenProvider.notifier).set(null);
    }
  }

  Future<void> _start(PushMessaging push) async {
    try {
      if (!await push.requestPermission()) return;
      final token = await push.token();
      if (token != null && ref.mounted && _trader) await _register(token);
    } on Exception {
      // The push service is unavailable on this device or build.
    }
  }

  Future<void> _register(String token) async {
    try {
      await ref.read(deviceApiProvider).register(token);
      if (ref.mounted && _trader) {
        ref.read(pushTokenProvider.notifier).set(token);
      }
    } on ApiFailure {
      // Registered again at the next sign-in or token change.
    }
  }

  Future<void> _launchTap(PushMessaging push) async {
    try {
      final data = await push.launchTap();
      if (data != null && ref.mounted) _tapped(data);
    } on Exception {
      // No launch tap to open.
    }
  }

  void _tapped(PushData data) {
    final tap = decodePushTap(data);
    if (tap != null) state = tap;
  }
}
