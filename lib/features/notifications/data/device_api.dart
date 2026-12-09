import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';
import '../../../core/json/json_read.dart';

/// `/me/devices` (SRS 3.2.5, NSF-15; checked on backend develop `0631362b`):
/// the installations the account receives push notifications on. A sign-out
/// with the token deactivates the device, so the app never deletes one here.
abstract interface class DeviceApi {
  /// `POST /me/devices` for an Android installation: the device's key. The
  /// server keeps one row per token, so registering again is harmless.
  Future<String> register(String fcmToken);
}

class DioDeviceApi implements DeviceApi {
  const DioDeviceApi(this._dio);

  final Dio _dio;

  @override
  Future<String> register(String fcmToken) => apiCall(
    () => _dio.post<Object?>(
      'me/devices',
      data: {'fcmToken': fcmToken, 'platform': 'ANDROID'},
    ),
    decodeDeviceId,
  );
}

/// `DeviceResponse{deviceId, platform, active}`: the key.
String decodeDeviceId(Object? body) {
  final json = asJsonObject(body, 'device');
  readString(json, 'platform');
  readBool(json, 'active');
  return readString(json, 'deviceId');
}

final deviceApiProvider = Provider<DeviceApi>(
  (ref) => DioDeviceApi(ref.watch(apiDioProvider)),
);
