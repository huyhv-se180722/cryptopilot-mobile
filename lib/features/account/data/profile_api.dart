import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';
import '../domain/profile.dart';

/// The Trader's `/me` profile calls of SCR-07 (UC-06, UC-08, BR-66, BR-67;
/// fe-guide user module). Admins have no profile endpoint. Every save
/// answers MSG14.
abstract interface class ProfileApi {
  /// `GET /me/profile`.
  Future<Profile> profile();

  /// `PUT /me/profile`: display name and trading defaults, all replaced.
  Future<void> updateProfile(ProfileUpdate update);

  /// `PUT /me/notification-preferences` (request `email`/`push`, response
  /// fields `notifyEmail`/`notifyPush`).
  Future<void> saveNotifications({required bool email, required bool push});

  /// `GET /me/risk-profile`.
  Future<RiskProfileParams> riskProfile();

  /// `PUT /me/risk-profile`; AGGRESSIVE without [confirmAggressive] is
  /// refused with MSG48.
  Future<void> chooseRiskProfile(
    RiskProfile riskProfile, {
    required bool confirmAggressive,
  });

  /// `GET /me/risk-questionnaire`.
  Future<List<RiskQuestion>> questionnaire();

  /// `POST /me/risk-questionnaire`: question code → option code; scores the
  /// answers and saves nothing.
  Future<RiskSuggestion> suggest(Map<String, String> answers);
}

class DioProfileApi implements ProfileApi {
  const DioProfileApi(this._dio);

  final Dio _dio;

  @override
  Future<Profile> profile() =>
      apiCall(() => _dio.get<Object?>('me/profile'), decodeProfile);

  @override
  Future<void> updateProfile(ProfileUpdate update) => apiCall(
    () => _dio.put<Object?>('me/profile', data: update.toJson()),
    (_) {},
  );

  @override
  Future<void> saveNotifications({required bool email, required bool push}) =>
      apiCall(
        () => _dio.put<Object?>(
          'me/notification-preferences',
          data: {'email': email, 'push': push},
        ),
        (_) {},
      );

  @override
  Future<RiskProfileParams> riskProfile() =>
      apiCall(() => _dio.get<Object?>('me/risk-profile'), decodeRiskProfile);

  @override
  Future<void> chooseRiskProfile(
    RiskProfile riskProfile, {
    required bool confirmAggressive,
  }) => apiCall(
    () => _dio.put<Object?>(
      'me/risk-profile',
      data: {
        'riskProfile': riskProfile.wire,
        'confirmAggressive': confirmAggressive,
      },
    ),
    (_) {},
  );

  @override
  Future<List<RiskQuestion>> questionnaire() => apiCall(
    () => _dio.get<Object?>('me/risk-questionnaire'),
    decodeQuestionnaire,
  );

  @override
  Future<RiskSuggestion> suggest(Map<String, String> answers) => apiCall(
    () =>
        _dio.post<Object?>('me/risk-questionnaire', data: {'answers': answers}),
    decodeSuggestion,
  );
}

final profileApiProvider = Provider<ProfileApi>(
  (ref) => DioProfileApi(ref.watch(apiDioProvider)),
);
