/// Where the app finds the backend and the website, read once from
/// `--dart-define` at build time.
///
/// Defaults suit a debug build on the Android emulator, where the host machine
/// is `10.0.2.2`. Release builds must pass HTTPS and WSS addresses.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.wsUrl,
    required this.webBaseUrl,
    this.firebase,
  });

  factory AppConfig.fromEnvironment() => AppConfig(
    apiBaseUrl: const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8080/api/v1',
    ),
    wsUrl: const String.fromEnvironment(
      'WS_URL',
      defaultValue: 'ws://10.0.2.2:8080/ws',
    ),
    webBaseUrl: const String.fromEnvironment(
      'WEB_BASE_URL',
      defaultValue: 'http://10.0.2.2:5173',
    ),
    firebase: FirebaseSettings.fromEnvironment(),
  );

  /// REST root, ending in `/api/v1`, without a trailing slash.
  final String apiBaseUrl;

  /// STOMP endpoint.
  final String wsUrl;

  /// The web client, for the screens that exist only there (SRS 3.1.1).
  final String webBaseUrl;

  /// The Android app of the Firebase project, for push notifications (T-092,
  /// D-167); null when the build was given none, and then push stays off.
  final FirebaseSettings? firebase;
}

/// The values of the app's `google-services.json`, passed as `--dart-define`
/// (or `--dart-define-from-file`) so that no Firebase file is committed.
class FirebaseSettings {
  const FirebaseSettings({
    required this.apiKey,
    required this.appId,
    required this.senderId,
    required this.projectId,
  });

  /// Null unless all four values were given.
  static FirebaseSettings? fromEnvironment() => of(
    apiKey: const String.fromEnvironment('FIREBASE_API_KEY'),
    appId: const String.fromEnvironment('FIREBASE_APP_ID'),
    senderId: const String.fromEnvironment('FIREBASE_SENDER_ID'),
    projectId: const String.fromEnvironment('FIREBASE_PROJECT_ID'),
  );

  static FirebaseSettings? of({
    required String apiKey,
    required String appId,
    required String senderId,
    required String projectId,
  }) {
    if ([apiKey, appId, senderId, projectId].any((v) => v.trim().isEmpty)) {
      return null;
    }
    return FirebaseSettings(
      apiKey: apiKey,
      appId: appId,
      senderId: senderId,
      projectId: projectId,
    );
  }

  /// `client[].api_key[].current_key`.
  final String apiKey;

  /// `client[].client_info.mobilesdk_app_id`.
  final String appId;

  /// `project_info.project_number`.
  final String senderId;

  /// `project_info.project_id`.
  final String projectId;
}
