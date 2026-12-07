import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../config/config_provider.dart';
import 'push_messaging.dart';

/// Firebase Cloud Messaging on Android (D-153, ADR-023, D-167). The only file
/// that knows Firebase; the project's values come from the build
/// ([FirebaseSettings]), not from a `google-services.json`.
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging(this._settings);

  final FirebaseSettings _settings;
  Future<FirebaseMessaging>? _messaging;

  Future<FirebaseMessaging> get _ready => _messaging ??= _start();

  Future<FirebaseMessaging> _start() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: _settings.apiKey,
          appId: _settings.appId,
          messagingSenderId: _settings.senderId,
          projectId: _settings.projectId,
        ),
      );
    }
    return FirebaseMessaging.instance;
  }

  @override
  bool get enabled => true;

  @override
  Future<bool> requestPermission() async {
    final settings = await (await _ready).requestPermission();
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => true,
      AuthorizationStatus.denied ||
      AuthorizationStatus.deniedPermanently ||
      AuthorizationStatus.notDetermined => false,
    };
  }

  // The registration token, not the installation id that `register()` and
  // `onRegistered` give: the backend sends to `message.token` (FcmPushSender),
  // where an installation id would be refused and its device deactivated.
  @override
  // ignore: deprecated_member_use
  Future<String?> token() async => (await _ready).getToken();

  @override
  Stream<String> get tokenRefreshes async* {
    // ignore: deprecated_member_use
    yield* (await _ready).onTokenRefresh;
  }

  @override
  Stream<PushData> get taps async* {
    await _ready;
    yield* FirebaseMessaging.onMessageOpenedApp.map(_dataOf);
  }

  @override
  Future<PushData?> launchTap() async {
    final message = await (await _ready).getInitialMessage();
    return message == null ? null : _dataOf(message);
  }

  static PushData _dataOf(RemoteMessage message) => {
    for (final MapEntry(:key, :value) in message.data.entries)
      if (value is String) key: value,
  };
}

/// The push service of this build: Firebase on Android when the build was
/// given its settings, none otherwise.
final pushMessagingProvider = Provider<PushMessaging>((ref) {
  final settings = ref.watch(appConfigProvider).firebase;
  if (settings == null ||
      kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android) {
    return const DisabledPushMessaging();
  }
  return FirebasePushMessaging(settings);
});
