// T-154 (D-165): the end-to-end evidence reads what the integration tests
// print, masks the password and reports a failed check as a failed suite.
import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/e2e_log.dart';

void main() {
  test('reads CHECK, SHOT and PROBLEM lines; ignores the rest', () {
    final ok = parseE2eLine(
      'I/flutter ( 4242): CHECK:OK spot buy fills — 0.010 BTC at 76000.00',
    );
    expect(ok, isA<CheckLine>());
    final check = (ok! as CheckLine).check;
    expect(
      (check.passed, check.name, check.detail),
      (true, 'spot buy fills', '0.010 BTC at 76000.00'),
    );

    final fail = parseE2eLine('CHECK:FAIL wallet moves') as CheckLine?;
    expect(
      (fail!.check.passed, fail.check.name, fail.check.detail),
      (false, 'wallet moves', ''),
    );

    expect((parseE2eLine('SHOT:29-coins')! as ShotLine).name, '29-coins');
    expect(
      (parseE2eLine('PROBLEM:home: overflow')! as ProblemLine).text,
      'home: overflow',
    );
    expect(parseE2eLine('00:12 +1: All tests passed!'), isNull);
  });

  test('masks every secret', () {
    expect(
      mask('--dart-define=LOGIN_PASSWORD=S3cret! and S3cret!', ['S3cret!', '']),
      '--dart-define=LOGIN_PASSWORD=*** and ***',
    );
  });

  test('a suite passes only with exit 0, no problem and every check OK', () {
    E2eSuite suite() => E2eSuite('trade_flow')
      ..exitCode = 0
      ..checks.add(E2eCheck(true, 'a', ''));

    expect(suite().passed, isTrue);
    expect((suite()..exitCode = 1).passed, isFalse);
    expect((suite()..problems.add('x')).passed, isFalse);
    expect((suite()..checks.add(E2eCheck(false, 'b', ''))).passed, isFalse);
  });

  test('the page lists checks, problems and screenshots, escaped', () {
    final suite = E2eSuite('device_check')
      ..exitCode = 1
      ..checks.add(E2eCheck(false, 'price < 0 & "odd"', 'x'))
      ..problems.add('home: <overflow>')
      ..shots.add('screenshots/device_check_01_home.png');
    final html = e2eHtml([suite], env: {'Device': 'emulator-5554'});

    expect(html, contains('A suite failed'));
    expect(html, contains('price &lt; 0 &amp; &quot;odd&quot;'));
    expect(html, contains('home: &lt;overflow&gt;'));
    expect(html, contains('src="screenshots/device_check_01_home.png"'));
    expect(e2eChecks([suite]).single.passed, isFalse);
  });
}
