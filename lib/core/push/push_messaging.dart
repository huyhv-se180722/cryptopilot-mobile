import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The `data` of a push message, string values only (FCM sends strings).
typedef PushData = Map<String, String>;

/// The device's push service (NSF-15, T-092): permission, the messaging token
/// and the taps on the notifications the system showed. Messages that arrive
/// while the app is open are not read here: the realtime queue already shows
/// them as a banner (D-167).
abstract interface class PushMessaging {
  /// False when this build has no push service (no Firebase settings, not
  /// Android): every other call then does nothing.
  bool get enabled;

  /// Asks to show notifications (Android 13 and later); true when allowed.
  Future<bool> requestPermission();

  /// The token that addresses this installation, or null if none was issued.
  Future<String?> token();

  /// A new token replacing the previous one.
  Stream<String> get tokenRefreshes;

  /// Taps on a notification while the app was in the background.
  Stream<PushData> get taps;

  /// The tap that started the app from closed, at most once.
  Future<PushData?> launchTap();
}

/// No push service: web builds, tests and builds without Firebase settings.
class DisabledPushMessaging implements PushMessaging {
  const DisabledPushMessaging();

  @override
  bool get enabled => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Stream<PushData> get taps => const Stream.empty();

  @override
  Future<PushData?> launchTap() async => null;
}

/// The token registered for the signed-in account, sent with the sign-out so
/// that the server stops pushing to this installation (SRS 3.2.5).
final pushTokenProvider = NotifierProvider<PushToken, String?>(PushToken.new);

class PushToken extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? token) => state = token;
}
