// Reads the lines the integration tests print (`CHECK:OK|FAIL name — detail`,
// `SHOT:name`, `PROBLEM:text`) and writes the end-to-end part of the evidence.
import 'report.dart' show Check;
import 'test_results.dart' show xmlEscape;

class E2eCheck {
  E2eCheck(this.passed, this.name, this.detail);

  final bool passed;
  final String name;
  final String detail;
}

class E2eSuite {
  E2eSuite(this.name);

  final String name;
  final checks = <E2eCheck>[];
  final problems = <String>[];

  /// Screenshot files relative to the `05_e2e` folder, in order.
  final shots = <String>[];
  int exitCode = -1;
  int millis = 0;

  bool get passed =>
      exitCode == 0 && problems.isEmpty && checks.every((c) => c.passed);
}

final _check = RegExp(r'CHECK:(OK|FAIL) (.*?)(?: — (.*))?$');
final _shot = RegExp(r'SHOT:(\S+)');
final _problem = RegExp(r'PROBLEM:(.*)$');

/// What one output line announces; `null` for any other line.
sealed class E2eLine {}

class CheckLine extends E2eLine {
  CheckLine(this.check);
  final E2eCheck check;
}

class ShotLine extends E2eLine {
  ShotLine(this.name);
  final String name;
}

class ProblemLine extends E2eLine {
  ProblemLine(this.text);
  final String text;
}

E2eLine? parseE2eLine(String line) {
  final check = _check.firstMatch(line);
  if (check != null) {
    return CheckLine(
      E2eCheck(
        check.group(1) == 'OK',
        check.group(2)!.trim(),
        (check.group(3) ?? '').trim(),
      ),
    );
  }
  final shot = _shot.firstMatch(line);
  if (shot != null) return ShotLine(shot.group(1)!);
  final problem = _problem.firstMatch(line);
  if (problem != null) return ProblemLine(problem.group(1)!.trim());
  return null;
}

/// Replaces every secret value in [text] (the password of `--dart-define`).
String mask(String text, Iterable<String> secrets) {
  var out = text;
  for (final s in secrets) {
    if (s.isNotEmpty) out = out.replaceAll(s, '***');
  }
  return out;
}

List<Check> e2eChecks(List<E2eSuite> suites) => [
  for (final s in suites)
    Check(
      'End to end: ${s.name}',
      s.passed,
      '${s.checks.where((c) => c.passed).length}/${s.checks.length} checks, '
          '${s.problems.length} render problems, ${s.shots.length} screenshots, '
          'exit code ${s.exitCode}',
    ),
];

String e2eHtml(List<E2eSuite> suites, {required Map<String, String> env}) {
  String e(String t) => xmlEscape(t);
  final passed = suites.every((s) => s.passed);
  final out = StringBuffer()
    ..writeln('<!doctype html><html lang="en"><head><meta charset="utf-8">')
    ..writeln('<title>CryptoPilot mobile — end-to-end evidence</title>')
    ..writeln(
      '<style>body{font:14px/1.5 system-ui,"Segoe UI",Roboto,sans-serif;'
      'margin:32px;max-width:1100px;color:#1b1f24}h2{margin-top:28px;'
      'border-bottom:1px solid #d9dee4}table{border-collapse:collapse;'
      'width:100%}td,th{border-bottom:1px solid #d9dee4;padding:5px 8px;'
      'text-align:left;vertical-align:top}th{background:#f4f6f8}.ok{color:'
      '#1a7f37;font-weight:600}.fail{color:#cf222e;font-weight:600}.shots{'
      'display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr))'
      ';gap:12px}.shots figure{margin:0}.shots img{width:100%;border:1px '
      'solid #d9dee4;border-radius:6px}.shots figcaption{font-size:12px;'
      'color:#5b6470}@media print{figure,tr{break-inside:avoid}}</style>',
    )
    ..writeln('</head><body><h1>CryptoPilot mobile — end-to-end evidence</h1>')
    ..writeln(
      '<p class="${passed ? 'ok' : 'fail'}">'
      '${passed ? 'Every suite passed' : 'A suite failed'}</p><table>',
    );
  for (final MapEntry(:key, :value) in env.entries) {
    out.writeln('<tr><th>${e(key)}</th><td>${e(value)}</td></tr>');
  }
  out.writeln('</table>');
  for (final s in suites) {
    out
      ..writeln(
        '<h2>${e(s.name)} <span class="${s.passed ? 'ok' : 'fail'}">'
        '${s.passed ? 'PASS' : 'FAIL'}</span></h2>',
      )
      ..writeln(
        '<p>Exit code ${s.exitCode} · ${(s.millis / 1000).toStringAsFixed(0)} s · '
        'log <code>${e(s.name)}.log</code></p>',
      );
    if (s.checks.isNotEmpty) {
      out.writeln(
        '<table><tr><th>#</th><th>Check</th><th>Result</th>'
        '<th>Detail</th></tr>',
      );
      for (final (i, c) in s.checks.indexed) {
        out.writeln(
          '<tr><td>${i + 1}</td><td>${e(c.name)}</td><td class="'
          '${c.passed ? 'ok">OK' : 'fail">FAIL'}</td><td>${e(c.detail)}</td></tr>',
        );
      }
      out.writeln('</table>');
    }
    if (s.problems.isNotEmpty) {
      out.writeln('<h3>Render problems</h3><ul>');
      for (final p in s.problems) {
        out.writeln('<li class="fail">${e(p)}</li>');
      }
      out.writeln('</ul>');
    }
    if (s.shots.isNotEmpty) {
      out.writeln('<div class="shots">');
      for (final shot in s.shots) {
        out.writeln(
          '<figure><img src="${e(shot)}" alt="${e(shot)}" loading="lazy">'
          '<figcaption>${e(shot)}</figcaption></figure>',
        );
      }
      out.writeln('</div>');
    }
  }
  out.writeln('</body></html>');
  return out.toString();
}
