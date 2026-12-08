import 'dart:math' as math;

import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:cryptopilot_mobile/core/theme/cp_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x relative luminance of an opaque colour.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  // D-168: every text colour on every background of its own theme.
  for (final (name, cp) in [
    ('light', CpColors.light),
    ('dark', CpColors.dark),
  ]) {
    group('$name tokens (D-168)', () {
      final backgrounds = {
        'bg': cp.bg,
        'alt': cp.alt,
        'surface': cp.surface,
        'raised': cp.raised,
      };
      final texts = {
        'text': cp.text,
        'muted': cp.muted,
        'faint': cp.faint,
        'primary': cp.primary,
        'positive': cp.positive,
        'negative': cp.negative,
        'warning': cp.warning,
      };
      for (final t in texts.entries) {
        for (final b in backgrounds.entries) {
          test('${t.key} on ${b.key} reads at least 4.5:1', () {
            expect(
              _contrast(t.value, b.value),
              greaterThanOrEqualTo(4.5),
              reason: '${t.key} on ${b.key}',
            );
          });
        }
      }

      test('text on every fill reads at least 4.5:1', () {
        expect(_contrast(cp.onPrimary, cp.primary), greaterThanOrEqualTo(4.5));
        expect(
          _contrast(cp.onBrandFill, cp.brandFill),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(cp.onPositive, cp.positive),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(cp.onNegative, cp.negative),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('warning reads at least 4.5:1 on its own tint (Demo strip)', () {
        for (final b in backgrounds.values) {
          for (final alpha in [0.12, 0.15]) {
            final strip = Color.alphaBlend(
              cp.warning.withValues(alpha: alpha),
              b,
            );
            expect(_contrast(cp.warning, strip), greaterThanOrEqualTo(4.5));
          }
          final tinted = Color.alphaBlend(cp.warningTint, b);
          expect(_contrast(cp.warning, tinted), greaterThanOrEqualTo(4.5));
        }
      });

      test('the tints stay quiet fills (low alpha)', () {
        for (final tint in [cp.positiveTint, cp.negativeTint, cp.warningTint]) {
          expect(tint.a, lessThan(0.2));
        }
      });
    });
  }

  test('white reads at least 4.5:1 at both ends of the button gradient', () {
    for (final c in CpGradients.button.colors) {
      expect(_contrast(Colors.white, c), greaterThanOrEqualTo(4.5));
    }
  });

  test('copyWith and lerp carry the new tokens', () {
    final changed = CpColors.light.copyWith(
      alt: const Color(0xFF000001),
      faint: const Color(0xFF000002),
      brandFill: const Color(0xFF000003),
      chartFill: const Color(0xFF000004),
    );
    expect(changed.alt, const Color(0xFF000001));
    expect(changed.faint, const Color(0xFF000002));
    expect(changed.brandFill, const Color(0xFF000003));
    expect(changed.chartFill, const Color(0xFF000004));
    expect(changed.text, CpColors.light.text);

    final end = CpColors.light.lerp(CpColors.dark, 1);
    expect(end.alt, CpColors.dark.alt);
    expect(end.borderStrong, CpColors.dark.borderStrong);
    expect(end.positiveTint, CpColors.dark.positiveTint);
    expect(end.warningTint, CpColors.dark.warningTint);
    final start = CpColors.light.lerp(CpColors.dark, 0);
    expect(start.faint, CpColors.light.faint);
  });

  for (final brightness in Brightness.values) {
    test('the $brightness theme uses Inter and the v4 fills', () {
      final theme = appTheme(brightness);
      final cp = theme.extension<CpColors>()!;
      expect(theme.textTheme.bodyMedium!.fontFamily, CpText.family);
      expect(theme.textTheme.displaySmall!.fontFeatures, CpText.tabular);
      expect(theme.scaffoldBackgroundColor, cp.bg);
      final filled = theme.filledButtonTheme.style!;
      expect(filled.backgroundColor!.resolve({}), cp.brandFill);
      expect(filled.foregroundColor!.resolve({}), cp.onBrandFill);
      expect(filled.minimumSize!.resolve({})!.height, 48);
      final outlined = theme.outlinedButtonTheme.style!;
      expect(outlined.side!.resolve({})!.color, cp.borderStrong);
      expect(theme.dividerTheme.color, cp.border);
    });
  }

  group('type scale (T-172)', () {
    final theme = appTheme(Brightness.light);
    final t = theme.textTheme;
    final roles = <String, TextStyle?>{
      'displayLarge': t.displayLarge,
      'displayMedium': t.displayMedium,
      'displaySmall': t.displaySmall,
      'headlineLarge': t.headlineLarge,
      'headlineMedium': t.headlineMedium,
      'headlineSmall': t.headlineSmall,
      'titleLarge': t.titleLarge,
      'titleMedium': t.titleMedium,
      'titleSmall': t.titleSmall,
      'bodyLarge': t.bodyLarge,
      'bodyMedium': t.bodyMedium,
      'bodySmall': t.bodySmall,
      'labelLarge': t.labelLarge,
      'labelMedium': t.labelMedium,
      'labelSmall': t.labelSmall,
    };

    test('every role sits on the eight sizes, 11 the smallest', () {
      final scale = {32.0, 28.0, 20.0, 18.0, 16.0, 14.0, 12.0, 11.0};
      for (final MapEntry(:key, :value) in roles.entries) {
        expect(scale, contains(value!.fontSize), reason: key);
        expect(value.fontFamily, CpText.family, reason: key);
      }
    });

    test('weights are 400, 500 or 600 only (Inter is bundled without 700)', () {
      final weights = {FontWeight.w400, FontWeight.w500, FontWeight.w600};
      for (final MapEntry(:key, :value) in roles.entries) {
        expect(weights, contains(value!.fontWeight), reason: key);
      }
      expect(CpText.button.fontWeight, FontWeight.w600);
      expect(CpText.label.fontWeight, FontWeight.w600);
    });

    test('the sizes of each kind of text', () {
      expect(t.displaySmall!.fontSize, 32);
      expect(CpText.display.fontSize, 32);
      expect(t.headlineMedium!.fontSize, 28);
      expect(t.headlineSmall!.fontSize, 20);
      expect(t.titleLarge!.fontSize, 18);
      expect(t.titleMedium!.fontSize, 16);
      expect(t.bodyLarge!.fontSize, 16);
      expect(t.bodyMedium!.fontSize, 14);
      expect(t.bodySmall!.fontSize, 12);
      expect(t.labelSmall!.fontSize, 11);
      expect(CpText.button.fontSize, 16);
    });

    test('the large figures use figures of equal width', () {
      expect(t.displaySmall!.fontFeatures, CpText.tabular);
      expect(t.headlineSmall!.fontFeatures, CpText.tabular);
    });

    test('no extra letter spacing on the Material roles', () {
      for (final role in [
        'titleMedium',
        'titleSmall',
        'bodySmall',
        'labelSmall',
      ]) {
        expect(roles[role]!.letterSpacing, 0, reason: role);
      }
    });

    test('app bars, dialogs, buttons and the tab bar take the scale', () {
      expect(theme.appBarTheme.titleTextStyle!.fontSize, 18);
      expect(theme.dialogTheme.titleTextStyle!.fontSize, 18);
      final button = theme.filledButtonTheme.style!.textStyle!.resolve({})!;
      expect(button.fontSize, 16);
      final nav = theme.navigationBarTheme.labelTextStyle!.resolve({})!;
      expect(nav.fontSize, 11);
      expect(nav.fontWeight, FontWeight.w500);
    });
  });

  test('the Inter weights and their licence are bundled', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final weight in ['Regular', 'Medium', 'SemiBold']) {
      final data = await rootBundle.load('assets/fonts/Inter-$weight.ttf');
      expect(data.lengthInBytes, greaterThan(100000), reason: weight);
    }
    final licence = await rootBundle.loadString('assets/fonts/Inter-OFL.txt');
    expect(licence, contains('SIL Open Font License'));
  });
}
