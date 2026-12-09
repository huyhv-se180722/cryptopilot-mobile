// T-154 (D-165): the evidence tool reads the `flutter test` JSON events and the
// lcov file correctly, so the report and the gates tell the truth.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/coverage.dart';
import '../../tool/src/report.dart';
import '../../tool/src/test_results.dart';

String _events(List<Map<String, Object?>> events) =>
    events.map(jsonEncode).join('\n');

final _run = _events([
  {'type': 'start', 'protocolVersion': '0.1.1', 'time': 0},
  {
    'type': 'suite',
    'suite': {'id': 0, 'platform': 'vm', 'path': r'D:\repo\test\a_test.dart'},
    'time': 1,
  },
  {
    'type': 'suite',
    'suite': {
      'id': 1,
      'platform': 'vm',
      'path': '/home/runner/work/repo/repo/test/core/b_test.dart',
    },
    'time': 1,
  },
  {
    'type': 'testStart',
    'test': {'id': 1, 'name': 'loading a_test.dart', 'suiteID': 0},
    'time': 2,
  },
  {
    'type': 'testDone',
    'testID': 1,
    'result': 'success',
    'hidden': true,
    'skipped': false,
    'time': 50,
  },
  {
    'type': 'testStart',
    'test': {'id': 2, 'name': 'Home shows the score', 'suiteID': 0},
    'time': 100,
  },
  {'type': 'print', 'testID': 2, 'message': 'CHECK: ok', 'time': 110},
  {
    'type': 'testDone',
    'testID': 2,
    'result': 'success',
    'hidden': false,
    'skipped': false,
    'time': 350,
  },
  {
    'type': 'testStart',
    'test': {'id': 3, 'name': 'decoder rejects <bad> & "odd"', 'suiteID': 1},
    'time': 400,
  },
  {
    'type': 'error',
    'testID': 3,
    'error': '\u001b[31mExpected: 1\nActual: 2\u001b[0m',
    'stackTrace': 'at b_test.dart:12',
    'isFailure': true,
    'time': 420,
  },
  {
    'type': 'testDone',
    'testID': 3,
    'result': 'failure',
    'hidden': false,
    'skipped': false,
    'time': 430,
  },
  {
    'type': 'testStart',
    'test': {'id': 4, 'name': 'later', 'suiteID': 1},
    'time': 440,
  },
  {
    'type': 'testDone',
    'testID': 4,
    'result': 'success',
    'hidden': false,
    'skipped': true,
    'time': 441,
  },
  {
    'type': 'testStart',
    'test': {'id': 5, 'name': 'loading c_test.dart', 'suiteID': 1},
    'time': 450,
  },
  {
    'type': 'testDone',
    'testID': 5,
    'result': 'error',
    'hidden': true,
    'skipped': false,
    'time': 460,
  },
  {'type': 'done', 'success': false, 'time': 500},
]);

const _lcov = '''
SF:lib\\features\\home\\data\\home_api.dart
DA:1,1
LF:10
LH:2
end_of_record
SF:lib\\features\\home\\presentation\\home_screen.dart
LF:30
LH:30
end_of_record
SF:lib/core/http/dio_client.dart
LF:20
LH:15
end_of_record
SF:lib/core/i18n/app_localizations_en.dart
LF:100
LH:0
end_of_record
SF:lib/main.dart
LF:4
LH:0
end_of_record
''';

void main() {
  group('test results', () {
    test('keeps visible tests and failed loads, with outcome and time', () {
      final run = parseTestEvents('noise before the events\n$_run');

      expect(run.cases.map((c) => c.name), [
        'Home shows the score',
        'decoder rejects <bad> & "odd"',
        'later',
        'loading c_test.dart',
      ]);
      expect(run.count(TestOutcome.passed), 1);
      expect(run.count(TestOutcome.failed), 2);
      expect(run.count(TestOutcome.skipped), 1);
      expect(run.success, isFalse);
      expect(run.millis, 500);
      expect(run.cases.first.millis, 250);
      expect(run.cases.first.output, ['CHECK: ok']);
    });

    test('names each file relative to the package on Windows and Linux', () {
      final run = parseTestEvents(_run);

      expect(run.bySuite().keys, ['test/a_test.dart', 'test/core/b_test.dart']);
    });

    test('JUnit XML counts, escapes and drops colour codes', () {
      final xml = toJUnitXml(
        parseTestEvents(_run),
        timestamp: DateTime.utc(2026, 11, 30, 8),
      );

      expect(
        xml,
        contains(
          '<testsuites name="cryptopilot_mobile" tests="4" failures="2" '
          'errors="0" skipped="1" time="0.500" '
          'timestamp="2026-11-30T08:00:00.000Z">',
        ),
      );
      expect(
        xml,
        contains(
          '<testcase classname="core.b_test" '
          'name="decoder rejects &lt;bad&gt; &amp; &quot;odd&quot;"',
        ),
      );
      expect(xml, contains('<failure message="Expected: 1">'));
      expect(xml, isNot(contains('\u001b')));
      expect(xml, contains('<skipped/>'));
      expect(xml, contains('<system-out>CHECK: ok</system-out>'));
    });
  });

  group('coverage', () {
    test('reads lcov with either path separator', () {
      final files = parseLcov(_lcov);

      expect(files.map((f) => f.path), [
        'lib/core/http/dio_client.dart',
        'lib/core/i18n/app_localizations_en.dart',
        'lib/features/home/data/home_api.dart',
        'lib/features/home/presentation/home_screen.dart',
        'lib/main.dart',
      ]);
    });

    test('leaves generated localizations out of the totals', () {
      final files = handWritten(parseLcov(_lcov));

      expect(files.any((f) => f.generated), isFalse);
      final total = Totals.of(files);
      expect((total.hit, total.found), (47, 64));
    });

    test('groups by area and by layer', () {
      final files = handWritten(parseLcov(_lcov));

      expect(byArea(files).map((k, v) => MapEntry(k, v.percent)), {
        'app': 0.0,
        'core/http': 75.0,
        'features/home/data': 20.0,
        'features/home/presentation': 100.0,
      });
      expect(byLayer(files).keys, ['core and app', 'data', 'presentation']);
      expect(byLayer(files)['data']!.percent, 20.0);
    });
  });

  group('report', () {
    test('states the verdict, every gate and the failed test', () {
      final html = summaryHtml(
        env: {'Commit': 'abc1234', 'Branch': 'chore/T-154'},
        checks: [
          Check('Format', true, '0 changed'),
          Check('Data layer ≥ 80 %', false, '20 %', enforced: false),
          Check('Tests', false, '1/4 passed'),
        ],
        tests: parseTestEvents(_run),
        coverage: handWritten(parseLcov(_lcov)),
        files: ['summary.html'],
      );

      expect(html, startsWith('<!doctype html>'));
      expect(html, contains('Gates failed'));
      expect(html, contains('<span class="tag warn">BELOW</span>'));
      expect(html, contains('<span class="tag fail">FAIL</span>'));
      expect(html, contains('decoder rejects &lt;bad&gt;'));
      expect(html, contains('<code>features/home/data</code>'));
    });

    test('passes when only a reported gate is below', () {
      final html = summaryHtml(
        env: const {},
        checks: [Check('Data layer', false, '20 %', enforced: false)],
        tests: null,
        coverage: const [],
        files: const [],
      );

      expect(html, contains('All gates passed'));
    });
  });
}
