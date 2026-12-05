// T-154 (D-165): helpers of the contract tests of the Dio adapters. Each test
// answers one recorded response and checks the request the adapter sent
// (method, path under `/api/v1/`, query, body) against the backend controller.
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'http_fakes.dart';

class Contract {
  final adapter = RecordingAdapter();
  late final Dio dio = dioOn(adapter);

  /// Answers [body] with [status], runs [call] and returns the request sent.
  /// The call must succeed; use [rejected] for a body the decoder refuses.
  Future<RequestOptions> sent(
    Future<Object?> Function() call, {
    int status = 200,
    Object? body = const <Object?>[],
  }) async {
    adapter.answers.add((status, body));
    await call();
    return adapter.requests.last;
  }

  /// Answers a body of the wrong shape: the decoder must refuse it, which the
  /// app shows as MSG43, instead of building a half-empty object.
  Future<RequestOptions> rejected(
    Future<Object?> Function() call, {
    Object? body = const {'unexpected': true},
  }) async {
    adapter.answers.add((200, body));
    await expectLater(call(), throwsA(isA<UnexpectedFailure>()));
    return adapter.requests.last;
  }

  /// Answers a problem body: the adapter must keep its code and MSG.
  Future<void> refused(
    Future<Object?> Function() call, {
    required int status,
    required String code,
    required String messageCode,
  }) async {
    adapter.answers.add((
      status,
      {'status': status, 'code': code, 'messageCode': messageCode},
    ));
    await expectLater(
      call(),
      throwsA(
        isA<ProblemFailure>()
            .having((f) => f.code, 'code', code)
            .having((f) => f.problem.messageCode, 'messageCode', messageCode)
            .having((f) => f.problem.status, 'status', status),
      ),
    );
  }
}

/// Checks one request: [query] and [data] are compared whole when given;
/// an empty query is checked by default.
void expectRequest(
  RequestOptions request,
  String method,
  String path, {
  Map<String, Object?> query = const {},
  Object? data,
}) {
  expect(request.method, method, reason: 'method of $path');
  expect(request.path, path);
  expect(request.queryParameters, query, reason: 'query of $path');
  if (data != null) expect(request.data, data, reason: 'body of $path');
}
