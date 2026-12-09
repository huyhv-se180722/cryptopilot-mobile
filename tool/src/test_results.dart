// Reads the `json` reporter of `flutter test` (the package:test JSON protocol:
// one event per line) and writes JUnit XML for the evidence folder.
import 'dart:convert';

enum TestOutcome { passed, failed, skipped }

class TestCaseResult {
  TestCaseResult({
    required this.suite,
    required this.name,
    required this.outcome,
    required this.millis,
    this.errors = const [],
    this.output = const [],
  });

  /// Test file, relative to the package (`test/features/home_test.dart`).
  final String suite;

  /// Full name with the group prefixes, as `flutter test` prints it.
  final String name;
  final TestOutcome outcome;
  final int millis;
  final List<String> errors;
  final List<String> output;
}

class TestRun {
  TestRun(this.cases, {required this.millis, required this.success});

  final List<TestCaseResult> cases;
  final int millis;

  /// The `done` event's verdict; false also when the run never finished.
  final bool success;

  int count(TestOutcome outcome) =>
      cases.where((c) => c.outcome == outcome).length;

  Map<String, List<TestCaseResult>> bySuite() {
    final suites = <String, List<TestCaseResult>>{};
    for (final c in cases) {
      suites.putIfAbsent(c.suite, () => []).add(c);
    }
    return suites;
  }
}

/// Parses the JSON lines; lines that are not events are ignored.
TestRun parseTestEvents(String jsonLines) {
  final suites = <int, String>{};
  final tests = <int, Map<String, Object?>>{};
  final started = <int, int>{};
  final errors = <int, List<String>>{};
  final output = <int, List<String>>{};
  final cases = <TestCaseResult>[];
  var millis = 0;
  var success = false;

  for (final line in const LineSplitter().convert(jsonLines)) {
    if (!line.startsWith('{')) continue;
    final Object? decoded;
    try {
      decoded = jsonDecode(line);
    } on FormatException {
      continue;
    }
    if (decoded is! Map<String, Object?>) continue;
    final event = decoded;
    switch (event['type']) {
      case 'suite':
        final suite = event['suite'];
        if (suite is Map<String, Object?>) {
          suites[_int(suite['id'])] = _relative(_string(suite['path']));
        }
      case 'testStart':
        final test = event['test'];
        if (test is Map<String, Object?>) {
          tests[_int(test['id'])] = test;
          started[_int(test['id'])] = _int(event['time']);
        }
      case 'error':
        final id = _int(event['testID']);
        errors
            .putIfAbsent(id, () => [])
            .add(
              '${_string(event['error'])}\n${_string(event['stackTrace'])}'
                  .trim(),
            );
      case 'print':
        output
            .putIfAbsent(_int(event['testID']), () => [])
            .add(_string(event['message']));
      case 'testDone':
        final id = _int(event['testID']);
        final test = tests[id];
        if (test == null) continue;
        final result = _string(event['result']);
        // Hidden tests are the loading of each file: kept only when it failed,
        // so a file that does not compile still shows as a failure.
        if (event['hidden'] == true && result == 'success') continue;
        final start = started[id] ?? 0;
        cases.add(
          TestCaseResult(
            suite: suites[_int(test['suiteID'])] ?? 'unknown',
            name: _string(test['name']),
            outcome: event['skipped'] == true
                ? TestOutcome.skipped
                : result == 'success'
                ? TestOutcome.passed
                : TestOutcome.failed,
            millis: _int(event['time']) - start,
            errors: errors[id] ?? const [],
            output: output[id] ?? const [],
          ),
        );
      case 'done':
        success = event['success'] == true;
        millis = _int(event['time']);
    }
  }
  return TestRun(cases, millis: millis, success: success);
}

/// JUnit XML as CI tools and test management tools read it.
String toJUnitXml(TestRun run, {required DateTime timestamp}) {
  final out = StringBuffer('<?xml version="1.0" encoding="UTF-8"?>\n');
  final stamp = timestamp.toUtc().toIso8601String();
  out.writeln(
    '<testsuites name="cryptopilot_mobile" tests="${run.cases.length}" '
    'failures="${run.count(TestOutcome.failed)}" errors="0" '
    'skipped="${run.count(TestOutcome.skipped)}" '
    'time="${_seconds(run.millis)}" timestamp="$stamp">',
  );
  for (final MapEntry(key: suite, value: cases) in run.bySuite().entries) {
    final time = cases.fold<int>(0, (sum, c) => sum + c.millis);
    out.writeln(
      '  <testsuite name="${xmlEscape(suite)}" tests="${cases.length}" '
      'failures="${cases.where((c) => c.outcome == TestOutcome.failed).length}" '
      'errors="0" '
      'skipped="${cases.where((c) => c.outcome == TestOutcome.skipped).length}" '
      'time="${_seconds(time)}" timestamp="$stamp">',
    );
    for (final c in cases) {
      out.write(
        '    <testcase classname="${xmlEscape(_className(suite))}" '
        'name="${xmlEscape(c.name)}" time="${_seconds(c.millis)}"',
      );
      if (c.outcome == TestOutcome.passed && c.output.isEmpty) {
        out.writeln('/>');
        continue;
      }
      out.writeln('>');
      if (c.outcome == TestOutcome.failed) {
        final first = c.errors.isEmpty ? 'failed' : c.errors.first;
        out.writeln(
          '      <failure message="${xmlEscape(first.split('\n').first)}">'
          '${xmlEscape(c.errors.join('\n\n'))}</failure>',
        );
      }
      if (c.outcome == TestOutcome.skipped) out.writeln('      <skipped/>');
      if (c.output.isNotEmpty) {
        out.writeln(
          '      <system-out>${xmlEscape(c.output.join('\n'))}</system-out>',
        );
      }
      out.writeln('    </testcase>');
    }
    out.writeln('  </testsuite>');
  }
  out.writeln('</testsuites>');
  return out.toString();
}

final _ansi = RegExp(r'\x1B\[[0-9;]*[A-Za-z]');
final _invalidXml = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]');

/// Escapes text for XML and HTML; drops terminal colour codes and characters
/// XML 1.0 does not allow.
String xmlEscape(String text) => text
    .replaceAll(_ansi, '')
    .replaceAll(_invalidXml, '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');

String _className(String suite) => suite
    .replaceAll(RegExp(r'\.dart$'), '')
    .replaceAll('/', '.')
    .replaceAll(RegExp(r'^test\.'), '');

String _seconds(int millis) => (millis / 1000).toStringAsFixed(3);

int _int(Object? value) => value is int ? value : 0;

String _string(Object? value) => value is String ? value : '';

/// `D:\repo\test\a_test.dart` or `/home/runner/work/repo/test/a_test.dart`
/// → `test/a_test.dart`.
String _relative(String path) {
  final normal = path.replaceAll(r'\', '/');
  final at = normal.lastIndexOf('/test/');
  if (at >= 0) return normal.substring(at + 1);
  return normal.startsWith('test/') ? normal : normal.split('/').last;
}
