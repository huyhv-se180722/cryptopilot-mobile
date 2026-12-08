import 'package:cryptopilot_mobile/core/format/decimal_format.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:cryptopilot_mobile/core/widgets/brand_surfaces.dart';
import 'package:cryptopilot_mobile/core/widgets/change_chip.dart';
import 'package:cryptopilot_mobile/core/widgets/diamond_slider.dart';
import 'package:cryptopilot_mobile/core/widgets/empty_state.dart';
import 'package:cryptopilot_mobile/core/widgets/list_row.dart';
import 'package:cryptopilot_mobile/core/widgets/metric_strip.dart';
import 'package:cryptopilot_mobile/core/widgets/plan_track.dart';
import 'package:cryptopilot_mobile/core/widgets/score_ring.dart';
import 'package:cryptopilot_mobile/core/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 360 dp screen in [brightness] at 130 % text (D-168 gate).
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme(brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(1.3),
        ),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
}

Widget _gallery({
  ValueChanged<int>? onStep,
  int? step = 50,
  VoidCallback? onRetry,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    SectionHeader(
      'Watchlist',
      action: TextButton(onPressed: () {}, child: const Text('Edit')),
    ),
    ListRow(
      leading: const CircleAvatar(radius: 16),
      title: const Text('BTC/USDT'),
      subtitle: const Text('Bitcoin'),
      trailing: const Text('96,842.10'),
      onTap: () {},
    ),
    const SectionBand(),
    Padding(
      padding: const EdgeInsets.all(20),
      // Three chips side by side need a Wrap at 130 % text on 360 dp.
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChangeChip.percent('2.84'),
          ChangeChip.percent('-1.06'),
          ChangeChip.percent('0.001'),
        ],
      ),
    ),
    const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: MetricStrip([
        Metric('Cash (free)', '5,740.95'),
        Metric('In orders', '1,910.00'),
        Metric('Coins value', '4,829.37'),
      ]),
    ),
    const Padding(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          ScoreRing(
            score: 72,
            large: true,
            size: 92,
            semanticLabel: 'Setup score 72 of 100',
          ),
          SizedBox(width: 16),
          ScoreRing(score: null, semanticLabel: 'No setup score yet'),
          SizedBox(width: 16),
          Expanded(child: ScoreBar(fraction: 0.84)),
        ],
      ),
    ),
    const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          PlanTrack(
            position: 0.61,
            semanticLabel: '61% of the way to take profit',
          ),
          PlanTrackLabels(
            left: 'SL 94,800',
            middle: 'Entry 96,200',
            right: 'TP 99,400',
          ),
        ],
      ),
    ),
    Padding(
      padding: const EdgeInsets.all(20),
      child: DiamondSlider(
        value: step,
        onChanged: onStep ?? (_) {},
        semanticLabel: 'Share of balance',
      ),
    ),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GradientButton(label: 'Continue', onPressed: () {}),
    ),
    const Padding(
      padding: EdgeInsets.all(20),
      child: BrandHero(child: Text('12,480.32 USDT')),
    ),
    const Padding(
      padding: EdgeInsets.all(20),
      child: GradientBorder(
        child: Padding(padding: EdgeInsets.all(16), child: Text('Premium')),
      ),
    ),
    EmptyState(
      message: 'Your watchlist is empty',
      icon: Icons.star_border,
      action: TextButton(onPressed: () {}, child: const Text('Browse markets')),
    ),
    ErrorState(
      message: 'Could not load the list.',
      retryKey: const Key('retry'),
      onRetry: onRetry ?? () {},
    ),
    const Padding(
      padding: EdgeInsets.all(20),
      child: SkeletonBlock(width: 120),
    ),
  ],
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      '$brightness, 360 dp, 130 % text: the v4 components fit and pass the guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _gallery(), brightness: brightness);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );
  }

  testWidgets(
    'ChangeChip.percent signs the text and follows the written sign',
    (tester) async {
      await _pump(tester, _gallery());
      final chips = tester
          .widgetList<ChangeChip>(find.byType(ChangeChip))
          .toList();
      expect(chips[0].text, '+2.84%');
      expect(chips[0].direction, Direction.up);
      expect(chips[1].text, '−1.06%');
      expect(chips[1].direction, Direction.down);
      // 0.001 rounds to "0.00%": no direction shown by colour either.
      expect(chips[2].direction, Direction.flat);
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byWidget(chips[0]),
          matching: find.byType(Text),
        ),
      );
      expect(text.style!.color, CpColors.light.positive);
    },
  );

  testWidgets('screen readers hear the score, the plan track and the slider', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _gallery());
    expect(find.bySemanticsLabel('Setup score 72 of 100'), findsOneWidget);
    expect(find.bySemanticsLabel('No setup score yet'), findsOneWidget);
    expect(
      find.bySemanticsLabel('61% of the way to take profit'),
      findsOneWidget,
    );
    final slider = tester.getSemantics(
      find.bySemanticsLabel('Share of balance'),
    );
    expect(slider.value, '50%');
    expect(slider.increasedValue, '75%');
    expect(slider.decreasedValue, '25%');
    expect(slider, isSemantics(isSlider: true));
    handle.dispose();
  });

  testWidgets('a null score shows a dash, a number score shows the number', (
    tester,
  ) async {
    await _pump(tester, _gallery());
    expect(find.text('72'), findsOneWidget);
    expect(find.text('/ 100'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
  });

  testWidgets('a tap on a diamond picks its step', (tester) async {
    int? picked;
    await _pump(tester, _gallery(onStep: (v) => picked = v));
    await tester.ensureVisible(find.byKey(const Key('diamond-step-75')));
    await tester.tap(find.byKey(const Key('diamond-step-75')));
    expect(picked, 75);
    await tester.tap(find.byKey(const Key('diamond-step-0')));
    expect(picked, 0);
  });

  testWidgets('a short plan puts the profit zone on the left', (tester) async {
    await _pump(
      tester,
      const SizedBox(
        width: 300,
        child: PlanTrack(position: 0.4, short: true, semanticLabel: 'short'),
      ),
    );
    final zones = tester
        .widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(PlanTrack),
            matching: find.byType(ColoredBox),
          ),
        )
        .map((b) => b.color)
        .toList();
    expect(zones.first, CpColors.light.positive);
    expect(zones.last, CpColors.light.negative);
  });

  testWidgets(
    'GradientButton: loading blocks the tap, null onPressed disables it',
    (tester) async {
      var taps = 0;
      await _pump(
        tester,
        Column(
          children: [
            GradientButton(
              key: const Key('busy'),
              label: 'Pay',
              loading: true,
              onPressed: () => taps++,
            ),
            const GradientButton(
              key: Key('off'),
              label: 'Pay',
              onPressed: null,
            ),
            GradientButton(
              key: const Key('on'),
              label: 'Pay',
              onPressed: () => taps++,
            ),
          ],
        ),
      );
      await tester.tap(find.byKey(const Key('busy')));
      await tester.tap(find.byKey(const Key('off')));
      expect(taps, 0);
      await tester.tap(find.byKey(const Key('on')));
      expect(taps, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    },
  );

  testWidgets('EmptyState keeps its icon and message, plus one action', (
    tester,
  ) async {
    await _pump(tester, _gallery());
    expect(find.byIcon(Icons.star_border), findsOneWidget);
    expect(find.text('Your watchlist is empty'), findsOneWidget);
    expect(find.text('Browse markets'), findsOneWidget);
  });

  testWidgets('ErrorState shows the message and retries on "Try again"', (
    tester,
  ) async {
    var retries = 0;
    await _pump(tester, _gallery(onRetry: () => retries++));
    expect(find.text('Could not load the list.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('retry')));
    await tester.tap(find.byKey(const Key('retry')));
    expect(retries, 1);
    expect(
      find.descendant(
        of: find.byKey(const Key('retry')),
        matching: find.text('Try again'),
      ),
      findsOneWidget,
    );
  });
}
