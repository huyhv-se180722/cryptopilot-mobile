// Writes the evidence report: one self-contained HTML page (no script, no
// external file) that prints to PDF as the test report of a run.
import 'coverage.dart';
import 'test_results.dart';

class Check {
  Check(this.name, this.passed, this.detail, {this.enforced = true});

  final String name;
  final bool passed;
  final String detail;

  /// Reported only; a failure does not fail the run.
  final bool enforced;
}

String _e(String text) => xmlEscape(text);

String _pct(double value) => '${value.toStringAsFixed(1)} %';

String _duration(int millis) {
  final seconds = millis ~/ 1000;
  return '${seconds ~/ 60} min ${(seconds % 60).toString().padLeft(2, '0')} s';
}

String _status(bool passed, {bool enforced = true}) => passed
    ? '<span class="tag pass">PASS</span>'
    : enforced
    ? '<span class="tag fail">FAIL</span>'
    : '<span class="tag warn">BELOW</span>';

String _bar(double percent) =>
    '<span class="bar"><span style="width:${percent.clamp(0, 100).toStringAsFixed(1)}%"></span></span>';

const _style = '''
:root{--fg:#1b1f24;--muted:#5b6470;--line:#d9dee4;--soft:#f4f6f8;--pass:#1a7f37;--fail:#cf222e;--warn:#9a6700;--accent:#0b5cad}
*{box-sizing:border-box}
body{font:14px/1.5 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;color:var(--fg);margin:0;padding:32px;max-width:1100px}
h1{font-size:24px;margin:0 0 4px}
h2{font-size:17px;margin:32px 0 8px;padding-bottom:4px;border-bottom:1px solid var(--line)}
.sub{color:var(--muted);margin:0 0 20px}
.verdict{display:inline-block;padding:6px 14px;border-radius:6px;font-weight:600;color:#fff}
.verdict.pass{background:var(--pass)}.verdict.fail{background:var(--fail)}
.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:12px;margin:16px 0}
.card{border:1px solid var(--line);border-radius:8px;padding:12px 14px}
.card b{display:block;font-size:22px;font-variant-numeric:tabular-nums}
.card span{color:var(--muted);font-size:12px}
table{border-collapse:collapse;width:100%;margin:8px 0}
th,td{border-bottom:1px solid var(--line);padding:6px 8px;text-align:left;vertical-align:top}
th{background:var(--soft);font-weight:600;font-size:13px}
td.n{text-align:right;font-variant-numeric:tabular-nums;white-space:nowrap}
code{font:12px/1.4 ui-monospace,Consolas,monospace}
pre{font:12px/1.4 ui-monospace,Consolas,monospace;background:var(--soft);padding:10px;overflow:auto;white-space:pre-wrap}
.tag{display:inline-block;padding:1px 8px;border-radius:10px;font-size:12px;font-weight:600;color:#fff}
.tag.pass{background:var(--pass)}.tag.fail{background:var(--fail)}.tag.warn{background:var(--warn)}
.bar{display:inline-block;width:90px;height:8px;background:var(--soft);border:1px solid var(--line);border-radius:4px;vertical-align:middle;margin-left:8px}
.bar span{display:block;height:100%;background:var(--accent);border-radius:3px}
.note{color:var(--muted);font-size:12px}
@media print{body{padding:0}h2{break-after:avoid}tr{break-inside:avoid}}
''';

String summaryHtml({
  required Map<String, String> env,
  required List<Check> checks,
  required TestRun? tests,
  required List<FileCoverage> coverage,
  required List<String> files,
}) {
  final passed = checks.every((c) => c.passed || !c.enforced);
  final total = Totals.of(coverage);
  final out = StringBuffer()
    ..writeln('<!doctype html><html lang="en"><head><meta charset="utf-8">')
    ..writeln(
      '<meta name="viewport" content="width=device-width,initial-scale=1">',
    )
    ..writeln(
      '<title>CryptoPilot mobile — test evidence ${_e(env['Commit'] ?? '')}</title>',
    )
    ..writeln('<style>$_style</style></head><body>')
    ..writeln('<h1>CryptoPilot mobile — test evidence</h1>')
    ..writeln(
      '<p class="sub">Commit <code>${_e(env['Commit'] ?? '?')}</code> on '
      '<code>${_e(env['Branch'] ?? '?')}</code> · ${_e(env['Started'] ?? '')} · '
      '${_e(env['Runner'] ?? '')}</p>',
    )
    ..writeln(
      '<span class="verdict ${passed ? 'pass' : 'fail'}">'
      '${passed ? 'All gates passed' : 'Gates failed'}</span>',
    );

  if (tests != null) {
    out
      ..writeln('<div class="cards">')
      ..writeln(_card('${tests.cases.length}', 'tests run'))
      ..writeln(_card('${tests.count(TestOutcome.passed)}', 'passed'))
      ..writeln(_card('${tests.count(TestOutcome.failed)}', 'failed'))
      ..writeln(_card('${tests.count(TestOutcome.skipped)}', 'skipped'))
      ..writeln(_card('${tests.bySuite().length}', 'test files'))
      ..writeln(_card(_pct(total.percent), 'line coverage'))
      ..writeln(_card(_duration(tests.millis), 'test time'))
      ..writeln('</div>');
  }

  out.writeln(
    '<h2>1. Gates</h2><table><tr><th>Gate</th><th>Result</th>'
    '<th>Detail</th></tr>',
  );
  for (final c in checks) {
    out.writeln(
      '<tr><td>${_e(c.name)}</td><td>${_status(c.passed, enforced: c.enforced)}'
      '</td><td>${_e(c.detail)}</td></tr>',
    );
  }
  out
    ..writeln('</table>')
    ..writeln('<h2>2. Environment</h2><table>');
  for (final MapEntry(:key, :value) in env.entries) {
    out.writeln(
      '<tr><th>${_e(key)}</th><td><code>${_e(value)}</code></td></tr>',
    );
  }
  out.writeln('</table>');

  if (tests != null) {
    final failed = tests.cases.where((c) => c.outcome == TestOutcome.failed);
    if (failed.isNotEmpty) {
      out.writeln('<h2>Failed tests</h2>');
      for (final c in failed) {
        out.writeln(
          '<p><b>${_e(c.name)}</b><br><code>${_e(c.suite)}</code></p>'
          '<pre>${_e(c.errors.join('\n\n'))}</pre>',
        );
      }
    }
    out.writeln(
      '<h2>3. Tests by file</h2><table><tr><th>File</th>'
      '<th>Tests</th><th>Passed</th><th>Failed</th><th>Skipped</th>'
      '<th>Time</th></tr>',
    );
    for (final MapEntry(key: suite, value: cases) in tests.bySuite().entries) {
      int n(TestOutcome o) => cases.where((c) => c.outcome == o).length;
      final time = cases.fold<int>(0, (sum, c) => sum + c.millis);
      out.writeln(
        '<tr><td><code>${_e(suite)}</code></td><td class="n">${cases.length}</td>'
        '<td class="n">${n(TestOutcome.passed)}</td>'
        '<td class="n">${n(TestOutcome.failed)}</td>'
        '<td class="n">${n(TestOutcome.skipped)}</td>'
        '<td class="n">${(time / 1000).toStringAsFixed(1)} s</td></tr>',
      );
    }
    out.writeln('</table>');
  }

  if (coverage.isNotEmpty) {
    out
      ..writeln('<h2>4. Line coverage by layer</h2>')
      ..writeln(_totalsTable(byLayer(coverage), 'Layer'))
      ..writeln('<h2>5. Line coverage by area</h2>')
      ..writeln(_totalsTable(byArea(coverage), 'Area'))
      ..writeln(
        '<p class="note">Generated localizations are left out. Every file is '
        'listed in <code>04_coverage/index.html</code>.</p>',
      );
  }

  out.writeln('<h2>6. Files in this evidence folder</h2><ul>');
  for (final f in files) {
    out.writeln('<li><code>${_e(f)}</code></li>');
  }
  out.writeln('</ul></body></html>');
  return out.toString();
}

/// Every hand-written file, lowest coverage first.
String coverageHtml(List<FileCoverage> coverage, {required String commit}) {
  final sorted = [...coverage]
    ..sort((a, b) {
      final byPercent = a.percent.compareTo(b.percent);
      return byPercent != 0 ? byPercent : a.path.compareTo(b.path);
    });
  final out = StringBuffer()
    ..writeln('<!doctype html><html lang="en"><head><meta charset="utf-8">')
    ..writeln('<title>Line coverage ${_e(commit)}</title>')
    ..writeln('<style>$_style</style></head><body>')
    ..writeln('<h1>Line coverage by file</h1>')
    ..writeln(
      '<p class="sub">Commit <code>${_e(commit)}</code> · total '
      '${_pct(Totals.of(coverage).percent)} · lowest first</p>',
    )
    ..writeln(
      '<table><tr><th>File</th><th>Lines hit</th><th>Coverage</th></tr>',
    );
  for (final f in sorted) {
    out.writeln(
      '<tr><td><code>${_e(f.path)}</code></td><td class="n">${f.hit}/${f.found}'
      '</td><td class="n">${_pct(f.percent)}${_bar(f.percent)}</td></tr>',
    );
  }
  out.writeln('</table></body></html>');
  return out.toString();
}

String _card(String value, String label) =>
    '<div class="card"><b>${_e(value)}</b><span>${_e(label)}</span></div>';

String _totalsTable(Map<String, Totals> totals, String label) {
  final out = StringBuffer(
    '<table><tr><th>$label</th><th>Lines hit</th><th>Coverage</th></tr>',
  );
  for (final MapEntry(:key, :value) in totals.entries) {
    out.writeln(
      '<tr><td><code>${_e(key)}</code></td><td class="n">${value.hit}/'
      '${value.found}</td><td class="n">${_pct(value.percent)}'
      '${_bar(value.percent)}</td></tr>',
    );
  }
  out.write('</table>');
  return out.toString();
}
