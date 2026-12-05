// T-154 (D-165): runs the end-to-end suites on an emulator or a phone against a
// running backend and keeps their evidence. Not on the CI (private backend,
// Docker, emulator).
//
//   $env:LOGIN_EMAIL='...'; $env:LOGIN_PASSWORD='...'
//   dart run tool/e2e_evidence.dart [--device emulator-5554]
//       [--suites device_check,trade_flow,real_backend] [--dark] [--out DIR]
//
// Credentials come from the environment only, so they stay out of the shell
// history; the password is masked in every log. For each suite it keeps the
// whole log, every `CHECK:` line and a screenshot (`adb exec-out screencap`)
// at each `SHOT:` line, in `<out>/05_e2e/` (default
// `test-evidence/<date>_<commit>/`, next to the gates' evidence), with
// `05_e2e/index.html` and `05_e2e/summary.json`. `real_backend` runs last: it
// uninstalls the app at its end. Exit code 1 when a suite fails.
import 'dart:convert';
import 'dart:io';

import 'src/e2e_log.dart';

Future<void> main(List<String> args) async {
  String? value(String name) {
    final at = args.indexOf(name);
    return at >= 0 && at + 1 < args.length ? args[at + 1] : null;
  }

  final env = Platform.environment;
  final email = env['LOGIN_EMAIL'] ?? '';
  final password = env['LOGIN_PASSWORD'] ?? '';
  if (email.isEmpty || password.isEmpty) {
    stderr.writeln('Set LOGIN_EMAIL and LOGIN_PASSWORD first.');
    exit(2);
  }
  final device = value('--device') ?? 'emulator-5554';
  final dark = args.contains('--dark');
  final suites = (value('--suites') ?? 'device_check,trade_flow,real_backend')
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  for (final s in suites) {
    if (!File('integration_test/${s}_test.dart').existsSync()) {
      stderr.writeln('No integration_test/${s}_test.dart.');
      exit(2);
    }
  }
  final state = await Process.run('adb', ['-s', device, 'get-state']);
  if ('${state.stdout}'.trim() != 'device') {
    stderr.writeln('Device $device is not ready: ${state.stderr}'.trim());
    exit(2);
  }

  final started = DateTime.now();
  final commit =
      '${(await Process.run('git', ['rev-parse', '--short=7', 'HEAD'])).stdout}'
          .trim();
  final day =
      '${started.year}-${started.month.toString().padLeft(2, '0')}-'
      '${started.day.toString().padLeft(2, '0')}';
  final out = Directory(
    '${value('--out') ?? 'test-evidence/${day}_$commit'}/05_e2e',
  );
  if (out.existsSync()) out.deleteSync(recursive: true);
  Directory('${out.path}/screenshots').createSync(recursive: true);

  final model = await Process.run('adb', [
    '-s',
    device,
    'shell',
    'getprop',
    'ro.product.model',
  ]);
  final release = await Process.run('adb', [
    '-s',
    device,
    'shell',
    'getprop',
    'ro.build.version.release',
  ]);
  final info = <String, String>{
    'Commit': commit,
    'Started': started.toIso8601String(),
    'Device':
        '$device, ${'${model.stdout}'.trim()}, Android '
        '${'${release.stdout}'.trim()}',
    'Backend': env['API_BASE_URL'] ?? 'default (10.0.2.2:8080)',
    'Account': email,
    'Theme': dark ? 'dark' : 'light',
  };

  final results = <E2eSuite>[];
  for (final name in suites) {
    stdout.writeln('\n== $name ==');
    final suite = E2eSuite(name);
    results.add(suite);
    final clock = Stopwatch()..start();
    final log = StringBuffer();
    final process = await Process.start('flutter', [
      'test',
      'integration_test/${name}_test.dart',
      '-d',
      device,
      '--dart-define=LOGIN_EMAIL=$email',
      '--dart-define=LOGIN_PASSWORD=$password',
      if (dark) '--dart-define=DARK=true',
      if (env['API_BASE_URL'] != null)
        '--dart-define=API_BASE_URL=${env['API_BASE_URL']}',
      if (env['WS_URL'] != null) '--dart-define=WS_URL=${env['WS_URL']}',
    ], runInShell: Platform.isWindows);
    final stderrDone = process.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .forEach((chunk) {
          final safe = mask(chunk, [password]);
          log.write(safe);
          stderr.write(safe);
        });
    await for (final line
        in process.stdout
            .transform(const Utf8Decoder(allowMalformed: true))
            .transform(const LineSplitter())) {
      final safe = mask(line, [password]);
      log.writeln(safe);
      stdout.writeln(safe);
      switch (parseE2eLine(safe)) {
        case CheckLine(:final check):
          suite.checks.add(check);
        case ProblemLine(:final text):
          suite.problems.add(text);
        case ShotLine(name: final shot):
          final file =
              'screenshots/${name}_${(suite.shots.length + 1).toString().padLeft(2, '0')}_$shot.png';
          final png = await Process.run('adb', [
            '-s',
            device,
            'exec-out',
            'screencap',
            '-p',
          ], stdoutEncoding: null);
          if (png.exitCode == 0) {
            File('${out.path}/$file').writeAsBytesSync(png.stdout as List<int>);
            suite.shots.add(file);
          } else {
            suite.problems.add('$shot: screenshot failed');
          }
        case null:
          break;
      }
    }
    await stderrDone;
    suite
      ..exitCode = await process.exitCode
      ..millis = clock.elapsedMilliseconds;
    File('${out.path}/$name.log').writeAsStringSync(log.toString());
    File('${out.path}/$name.checks.txt').writeAsStringSync(
      [
        for (final c in suite.checks)
          '${c.passed ? 'OK  ' : 'FAIL'} ${c.name} — ${c.detail}',
        for (final p in suite.problems) 'PROBLEM $p',
      ].join('\n'),
    );
  }

  info['Finished'] = DateTime.now().toIso8601String();
  File('${out.path}/index.html').writeAsStringSync(e2eHtml(results, env: info));
  File('${out.path}/summary.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'environment': info,
      'suites': [
        for (final s in results)
          {
            'name': s.name,
            'passed': s.passed,
            'exitCode': s.exitCode,
            'millis': s.millis,
            'checks': s.checks.length,
            'checksFailed': s.checks.where((c) => !c.passed).length,
            'problems': s.problems,
            'screenshots': s.shots,
          },
      ],
    }),
  );
  stdout.writeln('\n== End to end ==');
  for (final c in e2eChecks(results)) {
    stdout.writeln('${c.passed ? 'PASS' : 'FAIL'} ${c.name}: ${c.detail}');
  }
  stdout.writeln('Evidence: ${out.absolute.path}');
  exit(results.every((s) => s.passed) ? 0 : 1);
}
