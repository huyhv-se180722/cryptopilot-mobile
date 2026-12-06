import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/features/chart/application/chart_prefs.dart';
import 'package:cryptopilot_mobile/features/chart/presentation/metric_chart.dart';
import 'package:cryptopilot_mobile/features/chart/presentation/metric_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';

// A WebView can sit in one place only: two charts sharing one page crashed
// the PnL page on the device (two charts, the Assets chart kept below it).
void main() {
  final pages = <Object, FakeMetricSurface>{};

  Widget charts({required bool second}) => ProviderScope(
    overrides: [
      chartZoneProvider.overrideWithValue(Duration.zero),
      metricSurfaceProvider.overrideWith(
        (ref, chart) => pages.putIfAbsent(chart, FakeMetricSurface.new),
      ),
    ],
    child: MaterialApp(
      theme: appTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ListView(
          children: [
            const MetricChart(key: Key('one'), lines: [], label: 'one'),
            if (second)
              const MetricChart(key: Key('two'), lines: [], label: 'two'),
          ],
        ),
      ),
    ),
  );

  setUp(pages.clear);

  testWidgets('each chart on a screen draws on a page of its own', (
    tester,
  ) async {
    await tester.pumpWidget(charts(second: true));
    await tester.pump();

    expect(pages, hasLength(2));
    final [first, second] = pages.values.toList();
    expect(identical(first, second), isFalse);
    expect(first.warms, 1);
    expect(second.warms, 1);
    expect(find.byKey(const Key('metric-surface')), findsNWidgets(2));
  });

  testWidgets('a chart that leaves keeps the other chart on its page', (
    tester,
  ) async {
    await tester.pumpWidget(charts(second: true));
    await tester.pump();
    final first = pages.values.first;

    await tester.pumpWidget(charts(second: false));
    await tester.pump();

    expect(pages, hasLength(2), reason: 'no page made again');
    expect(first.warms, 1);
    expect(find.byKey(const Key('metric-surface')), findsOneWidget);
  });
}
