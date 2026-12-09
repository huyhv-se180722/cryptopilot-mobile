import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';
import '../domain/plan_detail.dart';
import '../domain/plan_form.dart';

/// SCR-17 (UC-16, UC-17; checked on backend develop 0631362b): the live
/// calculation, a new plan and the edit of a DRAFT.
abstract interface class PlanFormApi {
  /// Nothing is saved. 400 MSG01/MSG15/MSG16 on the fields (`capital` when
  /// the profile has no default capital, D-121; `quantity`, `notional` for
  /// the pair's limits); 403 MSG29; 404 MSG41; 503 MSG43, MSG63.
  Future<PlanCalculation> calculate(String pairId, PlanInputs inputs);

  /// 201: a DRAFT (MSG14), or ACTIVE / EXECUTED when [activate] (MSG19).
  /// As [calculate], and when activating: 400 MSG51 (send again with
  /// [confirmDeviation]), MSG01 `PAPER_INSUFFICIENT_*`; 409 MSG18, MSG27,
  /// MSG52, MSG58. A refused activation saves nothing.
  Future<PlanDetail> create(
    String pairId,
    PlanInputs inputs, {
    bool activate = false,
    bool confirmDeviation = false,
  });

  /// The DRAFT [id]; its pair is fixed. As [create]; 409 MSG43 once it is no
  /// longer a DRAFT.
  Future<PlanDetail> update(
    String id,
    PlanInputs inputs, {
    bool activate = false,
    bool confirmDeviation = false,
  });
}

class DioPlanFormApi implements PlanFormApi {
  const DioPlanFormApi(this._dio);

  final Dio _dio;

  @override
  Future<PlanCalculation> calculate(String pairId, PlanInputs inputs) =>
      apiCall(
        () => _dio.post<Object?>(
          'plans/calculate',
          data: {'pairId': pairId, ...inputs.toJson()},
        ),
        decodePlanCalculation,
      );

  @override
  Future<PlanDetail> create(
    String pairId,
    PlanInputs inputs, {
    bool activate = false,
    bool confirmDeviation = false,
  }) => apiCall(
    () => _dio.post<Object?>(
      'plans',
      data: {
        'pairId': pairId,
        ...inputs.toJson(),
        'activate': activate,
        'confirmDeviation': confirmDeviation,
      },
    ),
    decodePlanDetail,
  );

  @override
  Future<PlanDetail> update(
    String id,
    PlanInputs inputs, {
    bool activate = false,
    bool confirmDeviation = false,
  }) => apiCall(
    () => _dio.put<Object?>(
      'plans/${Uri.encodeComponent(id)}',
      data: {
        ...inputs.toJson(),
        'activate': activate,
        'confirmDeviation': confirmDeviation,
      },
    ),
    decodePlanDetail,
  );
}

final planFormApiProvider = Provider<PlanFormApi>(
  (ref) => DioPlanFormApi(ref.watch(apiDioProvider)),
);
