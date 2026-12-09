import 'package:flutter/material.dart';

/// The mobile app's colour tokens, visual language v4 (D-168): a flat base
/// built from the logo's navy and electric blue, one brand accent a screen.
/// Since D-168 the app no longer mirrors the web client's `--cp-*` tokens.
/// Every text colour here reads at least 4.5:1 on [bg], [alt], [surface] and
/// [raised] in its own theme (`test/core/theme_v4_test.dart`).
@immutable
class CpColors extends ThemeExtension<CpColors> {
  const CpColors({
    required this.bg,
    required this.alt,
    required this.surface,
    required this.raised,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.muted,
    required this.faint,
    required this.primary,
    required this.onPrimary,
    required this.brandFill,
    required this.onBrandFill,
    required this.positive,
    required this.negative,
    required this.onPositive,
    required this.onNegative,
    required this.positiveTint,
    required this.negativeTint,
    required this.warning,
    required this.warningTint,
    required this.accent,
    required this.chartFill,
  });

  static const light = CpColors(
    bg: Color(0xFFFFFFFF),
    alt: Color(0xFFF4F6FA),
    surface: Color(0xFFF3F6FB),
    raised: Color(0xFFEAF0F9),
    border: Color(0xFFE7EBF1),
    borderStrong: Color(0xFFD2D9E4),
    text: Color(0xFF0D1726),
    muted: Color(0xFF566174),
    faint: Color(0xFF656D7E),
    primary: Color(0xFF0068E0),
    onPrimary: Color(0xFFFFFFFF),
    brandFill: Color(0xFF0068E0),
    onBrandFill: Color(0xFFFFFFFF),
    positive: Color(0xFF0C7D4F),
    negative: Color(0xFFCC2F3F),
    onPositive: Color(0xFFFFFFFF),
    onNegative: Color(0xFFFFFFFF),
    positiveTint: Color(0x1A0C7D4F),
    negativeTint: Color(0x17CC2F3F),
    warning: Color(0xFF885304),
    warningTint: Color(0x26F2A428),
    accent: Color(0xFF0AA5C2),
    chartFill: Color(0x140068E0),
  );

  static const dark = CpColors(
    bg: Color(0xFF08111F),
    alt: Color(0xFF0C1626),
    surface: Color(0xFF101C30),
    raised: Color(0xFF142340),
    border: Color(0xFF1A2638),
    borderStrong: Color(0xFF27354A),
    text: Color(0xFFE9EEF6),
    muted: Color(0xFF8E9AAE),
    faint: Color(0xFF7C8BA5),
    primary: Color(0xFF4C96FF),
    onPrimary: Color(0xFF030712),
    brandFill: Color(0xFF0068E0),
    onBrandFill: Color(0xFFFFFFFF),
    positive: Color(0xFF22C08A),
    negative: Color(0xFFF64C5E),
    onPositive: Color(0xFF030712),
    onNegative: Color(0xFF030712),
    positiveTint: Color(0x2122C08A),
    negativeTint: Color(0x21F64C5E),
    warning: Color(0xFFF2AE45),
    warningTint: Color(0x21F2AE45),
    accent: Color(0xFF22D3EE),
    chartFill: Color(0x1F0076FB),
  );

  /// The screen background.
  final Color bg;

  /// The 8 dp band between the parts of a screen and other quiet fills.
  final Color alt;
  final Color surface;
  final Color raised;

  /// Hairlines between rows and around quiet groups.
  final Color border;

  /// Outlines of buttons, inputs and chips.
  final Color borderStrong;
  final Color text;
  final Color muted;

  /// Section labels, column heads and other tertiary text (still 4.5:1).
  final Color faint;

  /// Brand blue for text, icons and indicators on the screen background.
  final Color primary;

  /// Text and icons on a [primary] fill: white on the light-theme blue,
  /// near-black on the brighter dark-theme one, each at least 4.5:1, as
  /// [onPositive] (T-155: white on #3B82F6 was 3.68:1).
  final Color onPrimary;

  /// The fill of primary buttons in both themes (white text 5.2:1); the
  /// logo blue #0076FB is 4.2:1 under white text, so it stays decorative.
  final Color brandFill;
  final Color onBrandFill;

  /// Up, gains (shown with a sign as well, never by colour alone).
  final Color positive;

  /// Down, losses, errors.
  final Color negative;

  /// Text and icons on a [positive] or [negative] fill (buttons, change
  /// pills): white on the deeper light-theme colours, near-black on the
  /// brighter dark-theme ones, each at least 4.5:1 (T-148).
  final Color onPositive;
  final Color onNegative;

  /// Quiet fills behind a coloured change or tag; the text on them keeps
  /// [positive] / [negative] / [warning].
  final Color positiveTint;
  final Color negativeTint;
  final Color warning;
  final Color warningTint;

  /// Cyan, only inside the brand gradients ([CpGradients]).
  final Color accent;

  /// The area under line charts.
  final Color chartFill;

  @override
  CpColors copyWith({
    Color? bg,
    Color? alt,
    Color? surface,
    Color? raised,
    Color? border,
    Color? borderStrong,
    Color? text,
    Color? muted,
    Color? faint,
    Color? primary,
    Color? onPrimary,
    Color? brandFill,
    Color? onBrandFill,
    Color? positive,
    Color? negative,
    Color? onPositive,
    Color? onNegative,
    Color? positiveTint,
    Color? negativeTint,
    Color? warning,
    Color? warningTint,
    Color? accent,
    Color? chartFill,
  }) => CpColors(
    bg: bg ?? this.bg,
    alt: alt ?? this.alt,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    faint: faint ?? this.faint,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    brandFill: brandFill ?? this.brandFill,
    onBrandFill: onBrandFill ?? this.onBrandFill,
    positive: positive ?? this.positive,
    negative: negative ?? this.negative,
    onPositive: onPositive ?? this.onPositive,
    onNegative: onNegative ?? this.onNegative,
    positiveTint: positiveTint ?? this.positiveTint,
    negativeTint: negativeTint ?? this.negativeTint,
    warning: warning ?? this.warning,
    warningTint: warningTint ?? this.warningTint,
    accent: accent ?? this.accent,
    chartFill: chartFill ?? this.chartFill,
  );

  @override
  CpColors lerp(ThemeExtension<CpColors>? other, double t) {
    if (other is! CpColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return CpColors(
      bg: mix(bg, other.bg),
      alt: mix(alt, other.alt),
      surface: mix(surface, other.surface),
      raised: mix(raised, other.raised),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      faint: mix(faint, other.faint),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      brandFill: mix(brandFill, other.brandFill),
      onBrandFill: mix(onBrandFill, other.onBrandFill),
      positive: mix(positive, other.positive),
      negative: mix(negative, other.negative),
      onPositive: mix(onPositive, other.onPositive),
      onNegative: mix(onNegative, other.onNegative),
      positiveTint: mix(positiveTint, other.positiveTint),
      negativeTint: mix(negativeTint, other.negativeTint),
      warning: mix(warning, other.warning),
      warningTint: mix(warningTint, other.warningTint),
      accent: mix(accent, other.accent),
      chartFill: mix(chartFill, other.chartFill),
    );
  }
}

extension CpColorsOf on BuildContext {
  /// The app theme carries the tokens; a bare theme falls back to them.
  CpColors get cp {
    final theme = Theme.of(this);
    return theme.extension<CpColors>() ??
        (theme.brightness == Brightness.dark ? CpColors.dark : CpColors.light);
  }
}
