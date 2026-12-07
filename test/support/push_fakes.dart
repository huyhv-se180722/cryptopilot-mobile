import 'dart:async';

import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/push/push_messaging.dart';
import 'package:cryptopilot_mobile/features/notifications/data/device_api.dart';

/// A push service the test drives: permission, token, refreshes and taps.
class FakePushMessaging implements PushMessaging {
  bool allowed = true;
  String? currentToken = 'fcm-1';
  PushData? launch;
  Object? permissionError;
  int permissionRequests = 0;

  final refreshes = StreamController<String>.broadcast();
  final tapped = StreamController<PushData>.broadcast();

  @override
  bool get enabled => true;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (permissionError != null) throw permissionError!;
    return allowed;
  }

  @override
  Future<String?> token() async => currentToken;

  @override
  Stream<String> get tokenRefreshes => refreshes.stream;

  @override
  Stream<PushData> get taps => tapped.stream;

  @override
  Future<PushData?> launchTap() async {
    final first = launch;
    launch = null;
    return first;
  }
}

class FakeDeviceApi implements DeviceApi {
  final List<String> registered = [];
  ApiFailure? error;

  @override
  Future<String> register(String fcmToken) async {
    registered.add(fcmToken);
    if (error case final failure?) throw failure;
    return 'device-${registered.length}';
  }
}
