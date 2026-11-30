// T-154 (D-165): runs the gates of the mobile app and keeps the evidence.
//
//   dart run tool/test_evidence.dart [--out DIR] [--concurrency N]
//       [--min-coverage 87] [--min-data-coverage 80] [--data-gate report|enforce]
//
// Same command on the CI and on a laptop, from the repository root. It runs
// format, analyze and every test with coverage, and writes
// `test-evidence/<date>_<commit>/` (git-ignored):
//   00_env.txt, 01_format.txt, 02_analyze.txt, 03_tests.log, 03_tests.json,
//   03_tests.junit.xml, 04_coverage/{lcov.info,index.html}, summary.json,
//   summary.html (the report, printable to PDF).
// The exit code is 1 when an enforced gate fails, after everything is written.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'src/coverage.dart';
import 'src/report.dart';
import 'src/test_results.dart';

Future<void> main(List<String> args) async {
  final options = _Options.parse(args);
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('Run from the repository root.');
    exit(2);
  }
  final started = DateTime.now();
  final commit = (await _capture('git', [
    'rev-parse',
    '--short=7',
    'HEAD',
  ])).trim();
  final out = Directory(
    options.out ??
        'test-evidence/${_date(started)}_${commit.isEmpty ? 'nogit' : commit}',
  );
  if (out.existsSync()) out.deleteSync(recursive: true);
  Directory('${out.path}/04_coverage').createSync(recursive: true);

  final env = <String, String>{
    'Commit': (await _capture('git', ['rev-parse', 'HEAD'])).trim(),
    'Branch': _branch(
      await _capture('git', ['rev-parse', '--abbrev-ref', 'HEAD']),
    ),
    'Started': started.toIso8601String(),
    'Runner': Platform.environment['GITHUB_ACTIONS'] == 'true'
        ? 'GitHub Actions run ${Platform.environment['GITHUB_RUN_ID']} '
              'attempt ${Platform.environment['GITHUB_RUN_ATTEMPT']}, '
              '${Platform.operatingSystem}'
        : 'local, ${Platform.operatingSystem}',
    'OS': Platform.operatingSystemVersion,
    'Flutter': (await _capture('flutter', ['--version']))
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .take(4)
        .map((l) => l.trim())
        .join(' | '),
    'Test concurrency': '${options.concurrency}',
  };
  final checks = <Check>[];

  _step('format');
  final format = await _run('dart', [
    'format',
    '--output=none',
    '--set-exit-if-changed',
    '.',
  ], '${out.path}/01_format.txt');
  checks.add(
    Check('Format (dart format)', format.code == 0, _lastLine(format.output)),
  );

  _step('analyze');
  final analyze = await _run('flutter', [
    'analyze',
  ], '${out.path}/02_analyze.txt');
  checks.add(
    Check(
      'Static analysis (flutter analyze, strict casts, inference, raw types)',
      analyze.code == 0,
      _lastLine(analyze.output),
    ),
  );

  _step('test');
  final lcovFile = File('coverage/lcov.info');
  if (lcovFile.existsSync()) lcovFile.deleteSync();
  final jsonPath = '${out.path}/03_tests.json';
  final test = await _run('flutter', [
    'test',
    '-j',
    '${options.concurrency}',
    '--coverage',
    '--reporter',
    'expanded',
    '--file-reporter',
    'json:$jsonPath',
  ], '${out.path}/03_tests.log');
  TestRun? run;
  if (File(jsonPath).existsSync()) {
    run = parseTestEvents(File(jsonPath).readAsStringSync());
    File(
      '${out.path}/03_tests.junit.xml',
    ).writeAsStringSync(toJUnitXml(run, timestamp: started));
  }
  final failed = run?.count(TestOutcome.failed) ?? 0;
  checks.add(
    Check(
      'Unit and widget tests (flutter test)',
      test.code == 0 && run != null && run.success && failed == 0,
      run == null
          ? 'no results written (exit code ${test.code})'
          : '${run.count(TestOutcome.passed)}/${run.cases.length} passed, '
                '$failed failed, ${run.count(TestOutcome.skipped)} skipped',
    ),
  );

  var coverage = <FileCoverage>[];
  if (lcovFile.existsSync()) {
    lcovFile.copySync('${out.path}/04_coverage/lcov.info');
    coverage = handWritten(parseLcov(lcovFile.readAsStringSync()));
    File(
      '${out.path}/04_coverage/index.html',
    ).writeAsStringSync(coverageHtml(coverage, commit: commit));
  }
  final total = Totals.of(coverage);
  checks.add(
    Check(
      'Line coverage, hand-written code ≥ ${options.minCoverage} %',
      coverage.isNotEmpty && total.percent >= options.minCoverage,
      coverage.isEmpty
          ? 'no coverage written'
          : '${total.percent.toStringAsFixed(1)} % (${total.hit}/${total.found} lines)',
    ),
  );
  final data = byLayer(coverage)['data'];
  checks.add(
    Check(
      'Line coverage, data layer (Dio adapters) ≥ ${options.minDataCoverage} %',
      data != null && data.percent >= options.minDataCoverage,
      data == null
          ? 'no data layer measured'
          : '${data.percent.toStringAsFixed(1)} % (${data.hit}/${data.found} lines)'
                '${options.enforceDataGate ? '' : ' · reported, not enforced yet'}',
      enforced: options.enforceDataGate,
    ),
  );

  env['Finished'] = DateTime.now().toIso8601String();
  File('${out.path}/00_env.txt').writeAsStringSync(
    '${env.entries.map((e) => '${e.key}: ${e.value}').join('\n')}\n',
  );

  final passed = checks.every((c) => c.passed || !c.enforced);
  File('${out.path}/summary.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'passed': passed,
      'environment': env,
      'gates': [
        for (final c in checks)
          {
            'name': c.name,
            'passed': c.passed,
            'enforced': c.enforced,
            'detail': c.detail,
          },
      ],
      if (run != null)
        'tests': {
          'total': run.cases.length,
          'passed': run.count(TestOutcome.passed),
          'failed': failed,
          'skipped': run.count(TestOutcome.skipped),
          'files': run.bySuite().length,
          'millis': run.millis,
        },
      'coverage': {
        'total': total.percent,
        for (final MapEntry(:key, :value) in byLayer(coverage).entries)
          key: value.percent,
      },
    }),
  );
  final files =
      out
          .listSync(recursive: true)
          .whereType<File>()
          .map(
            (f) => f.path.substring(out.path.length + 1).replaceAll(r'\', '/'),
          )
          .toList()
        ..add('summary.html')
        ..sort();
  File('${out.path}/summary.html').writeAsStringSync(
    summaryHtml(
      env: env,
      checks: checks,
      tests: run,
      coverage: coverage,
      files: files,
    ),
  );

  final summaryPath = Platform.environment['GITHUB_STEP_SUMMARY'];
  if (summaryPath != null && summaryPath.isNotEmpty) {
    File(
      summaryPath,
    ).writeAsStringSync(_stepSummary(checks, passed), mode: FileMode.append);
  }

  stdout.writeln('\n== Gates ==');
  for (final c in checks) {
    final mark = c.passed ? 'PASS ' : (c.enforced ? 'FAIL ' : 'BELOW');
    stdout.writeln('$mark ${c.name}: ${c.detail}');
  }
  stdout.writeln('Evidence: ${out.absolute.path}');
  exit(passed ? 0 : 1);
}

class _Options {
  _Options({
    required this.out,
    required this.concurrency,
    required this.minCoverage,
    required this.minDataCoverage,
    required this.enforceDataGate,
  });

  factory _Options.parse(List<String> args) {
    String? value(String name) {
      final at = args.indexOf(name);
      return at >= 0 && at + 1 < args.length ? args[at + 1] : null;
    }

    return _Options(
      out: value('--out'),
      concurrency: int.tryParse(value('--concurrency') ?? '') ?? 2,
      minCoverage: double.tryParse(value('--min-coverage') ?? '') ?? 87,
      minDataCoverage:
          double.tryParse(value('--min-data-coverage') ?? '') ?? 80,
      enforceDataGate: value('--data-gate') == 'enforce',
    );
  }

  final String? out;
  final int concurrency;
  final double minCoverage;
  final double minDataCoverage;
  final bool enforceDataGate;
}

class _Result {
  _Result(this.code, this.output);

  final int code;
  final String output;
}

/// Runs a command, echoes its output and keeps it in [logPath].
Future<_Result> _run(
  String executable,
  List<String> args,
  String logPath,
) async {
  final process = await Process.start(
    executable,
    args,
    runInShell: Platform.isWindows,
  );
  final buffer = StringBuffer('\$ $executable ${args.join(' ')}\n');
  Future<void> pipe(Stream<List<int>> stream, IOSink sink) => stream
      .transform(const Utf8Decoder(allowMalformed: true))
      .forEach((chunk) {
        buffer.write(chunk);
        sink.write(chunk);
      });
  await Future.wait([
    pipe(process.stdout, stdout),
    pipe(process.stderr, stderr),
  ]);
  final code = await process.exitCode;
  buffer.writeln('\n[exit code $code]');
  File(logPath).writeAsStringSync(buffer.toString());
  return _Result(code, buffer.toString());
}

Future<String> _capture(String executable, List<String> args) async {
  try {
    final result = await Process.run(
      executable,
      args,
      runInShell: Platform.isWindows,
      stdoutEncoding: const Utf8Codec(allowMalformed: true),
    );
    return result.exitCode == 0 ? '${result.stdout}' : '';
  } on ProcessException {
    return '';
  }
}

/// The CI checks out a detached commit: name the branch from its variables.
String _branch(String local) {
  final env = Platform.environment;
  final head = env['GITHUB_HEAD_REF'];
  if (head != null && head.isNotEmpty) return '$head (pull request)';
  final ref = env['GITHUB_REF_NAME'];
  if (ref != null && ref.isNotEmpty) return ref;
  return local.trim().isEmpty ? 'unknown' : local.trim();
}

String _lastLine(String output) {
  final lines = output
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && !l.startsWith('[exit code'))
      .toList();
  return lines.isEmpty ? '' : lines.last;
}

String _date(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

void _step(String name) => stdout.writeln('\n== $name ==');

String _stepSummary(List<Check> checks, bool passed) {
  final out = StringBuffer(
    '### Test evidence: ${passed ? 'all gates passed' : 'gates failed'}\n\n'
    '| Gate | Result | Detail |\n|---|---|---|\n',
  );
  for (final c in checks) {
    final mark = c.passed
        ? 'PASS'
        : (c.enforced ? 'FAIL' : 'below (not enforced)');
    out.writeln('| ${c.name} | $mark | ${c.detail.replaceAll('|', '/')} |');
  }
  out.writeln(
    '\nThe full report is `summary.html` in the `test-evidence` artifact.',
  );
  return out.toString();
}
