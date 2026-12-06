import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';
import '../domain/performance.dart';

/// `/journal/performance/*` (SCR-23, UC-25; checked on backend develop
/// 0631362b). Every read takes the same filters; the breakdowns and the
/// equity curve need ADVANCED_PERFORMANCE (403 MSG29 otherwise); 400
/// MSG01/MSG15 on a filter.
abstract interface class PerformanceApi {
  /// What every plan gets, and the full metrics when the plan has them.
  Future<PerformanceSummary> summary([
    PerformanceFilter filter = const PerformanceFilter(),
  ]);

  /// Per pair, strategy or market, the highest net P/L first.
  Future<List<PerformanceRow>> breakdown(
    PerformanceGroup group,
    PerformanceFilter filter,
  );

  /// The cumulative net P/L per day with an exit, oldest first.
  Future<List<EquityPoint>> equityCurve(PerformanceFilter filter);
}

class DioPerformanceApi implements PerformanceApi {
  const DioPerformanceApi(this._dio);

  final Dio _dio;

  @override
  Future<PerformanceSummary> summary([
    PerformanceFilter filter = const PerformanceFilter(),
  ]) => apiCall(
    () => _dio.get<Object?>(
      'journal/performance/summary',
      queryParameters: filter.query,
    ),
    decodePerformanceSummary,
  );

  @override
  Future<List<PerformanceRow>> breakdown(
    PerformanceGroup group,
    PerformanceFilter filter,
  ) => apiCall(
    () => _dio.get<Object?>(
      'journal/performance/${group.path}',
      queryParameters: filter.query,
    ),
    decodePerformanceRows,
  );

  @override
  Future<List<EquityPoint>> equityCurve(PerformanceFilter filter) => apiCall(
    () => _dio.get<Object?>(
      'journal/performance/equity-curve',
      queryParameters: filter.query,
    ),
    decodeEquityCurve,
  );
}

final performanceApiProvider = Provider<PerformanceApi>(
  (ref) => DioPerformanceApi(ref.watch(apiDioProvider)),
);
