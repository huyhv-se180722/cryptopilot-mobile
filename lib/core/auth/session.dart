import 'dart:convert';

import '../json/json_read.dart';

enum UserRole { trader, admin }

UserRole decodeRole(String value) => switch (value) {
  'TRADER' => UserRole.trader,
  'ADMIN' => UserRole.admin,
  _ => throw DecodeException('role $value is unknown'),
};

String encodeRole(UserRole role) => switch (role) {
  UserRole.trader => 'TRADER',
  UserRole.admin => 'ADMIN',
};

/// The token pair of `/auth/login` and `/auth/refresh` (fe-guide auth chapter).
/// The access token lives in memory only; the refresh token is also kept in
/// secure storage so the session survives an app restart (T-088).
class Session {
  const Session({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
    required this.role,
  });

  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;
  final DateTime refreshTokenExpiresAt;
  final UserRole role;

  @override
  String toString() => 'Session($role, access until $accessTokenExpiresAt)';
}

Session decodeSession(Object? body) {
  final json = asJsonObject(body, 'session');
  return Session(
    accessToken: readString(json, 'accessToken'),
    accessTokenExpiresAt: readInstant(json, 'accessTokenExpiresAt'),
    refreshToken: readString(json, 'refreshToken'),
    refreshTokenExpiresAt: readInstant(json, 'refreshTokenExpiresAt'),
    role: decodeRole(readString(json, 'role')),
  );
}

/// What secure storage keeps between launches.
class StoredSession {
  const StoredSession({
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
    required this.role,
  });

  final String refreshToken;
  final DateTime refreshTokenExpiresAt;
  final UserRole role;
}

/// The `sub` claim of an access token: the caller's account id, also the
/// member id of their community page (the web reads it the same way). Read
/// only, never trusted for access; null when the token is not a readable
/// JWT.
String? tokenSubject(String accessToken) {
  final parts = accessToken.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return switch (payload) {
      {'sub': final String sub} when sub.isNotEmpty => sub,
      _ => null,
    };
  } on FormatException {
    return null;
  }
}
