import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';

/// The public auth calls of SCR-02 and SCR-04…06 (fe-guide auth module).
abstract interface class AuthApi {
  /// `POST /auth/register`: 201 MSG05; the account is not signed in and
  /// waits for the mailed link (UC-01). 409 MSG04 for a taken address.
  Future<void> register({
    required String email,
    required String displayName,
    required String password,
    required String confirmPassword,
    required bool acceptsDisclaimer,
  });

  /// `POST /auth/login`. 401 here is MSG08, never "session expired".
  Future<Session> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  /// `POST /auth/resend-verification`: 202 MSG05 whatever the address holds.
  Future<void> resendVerification(String email);

  /// `POST /auth/forgot-password`: 202 MSG12 for every address.
  Future<void> forgotPassword(String email);

  /// `POST /auth/reset-password`: 200 MSG13; every session of the account ends.
  Future<void> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  });
}

class DioAuthApi implements AuthApi {
  const DioAuthApi(this._dio);

  final Dio _dio;

  @override
  Future<void> register({
    required String email,
    required String displayName,
    required String password,
    required String confirmPassword,
    required bool acceptsDisclaimer,
  }) => apiCall(
    () => _dio.post<Object?>(
      'auth/register',
      data: {
        'email': email,
        'displayName': displayName,
        'password': password,
        'confirmPassword': confirmPassword,
        'acceptsDisclaimer': acceptsDisclaimer,
      },
    ),
    (_) {},
  );

  @override
  Future<Session> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) => apiCall(
    () => _dio.post<Object?>(
      'auth/login',
      data: {'email': email, 'password': password, 'rememberMe': rememberMe},
    ),
    decodeSession,
  );

  @override
  Future<void> resendVerification(String email) => apiCall(
    () =>
        _dio.post<Object?>('auth/resend-verification', data: {'email': email}),
    (_) {},
  );

  @override
  Future<void> forgotPassword(String email) => apiCall(
    () => _dio.post<Object?>('auth/forgot-password', data: {'email': email}),
    (_) {},
  );

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) => apiCall(
    () => _dio.post<Object?>(
      'auth/reset-password',
      data: {
        'token': token,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    ),
    (_) {},
  );
}

final authApiProvider = Provider<AuthApi>(
  (ref) => DioAuthApi(ref.watch(plainDioProvider)),
);

/// The Security tab of SCR-07 (UC-07): an auth call under `/me`, sent with
/// the access token. Trader or Admin.
abstract interface class PasswordApi {
  /// `PUT /me/password`: 200 MSG14 and the other sessions end; a wrong
  /// current password is 400 `CURRENT_PASSWORD_INCORRECT` (MSG08).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });
}

class DioPasswordApi implements PasswordApi {
  const DioPasswordApi(this._dio);

  final Dio _dio;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) => apiCall(
    () => _dio.put<Object?>(
      'me/password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    ),
    (_) {},
  );
}

final passwordApiProvider = Provider<PasswordApi>(
  (ref) => DioPasswordApi(ref.watch(apiDioProvider)),
);
