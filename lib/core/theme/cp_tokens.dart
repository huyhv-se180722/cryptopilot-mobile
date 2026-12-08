import 'package:flutter/material.dart';

/// Corner radii of visual language v4 (D-168).
abstract final class CpRadius {
  /// Thin bars: tracks, depth and ratio bars, the tab marker.
  static const double bar = 2;

  /// Tags and small badges.
  static const double tag = 6;

  /// Chips, range buttons, segmented controls.
  static const double chip = 8;

  /// Inputs.
  static const double input = 10;

  /// Buttons.
  static const double button = 12;

  /// Metric strips and other quiet groups.
  static const double group = 14;

  /// The Demo hero card, plan tiers, sheets and dialogs.
  static const double card = 18;

  /// Round ends, half the height of what it shapes (the 48 dp reaction
  /// buttons' ink).
  static const double pill = 999;
}

/// Spacing steps of visual language v4 (D-168).
abstract final class CpSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  /// Screen padding left and right.
  static const double page = 20;
  static const double xl = 24;

  /// The height of the band between the parts of a screen.
  static const double band = 8;
}

/// The brand gradients: each one appears only in the places D-168 names.
abstract final class CpGradients {
  /// Logo blue to cyan: the diamond Trade button, score rings, score bars.
  /// Decorative only: no text sits on it.
  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0076FB), Color(0xFF22D3EE)],
  );

  /// Primary buttons: white text reads at least 4.6:1 at both ends.
  static const button = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0060D0), Color(0xFF0070EA)],
  );

  /// The border of the Premium plan.
  static const premium = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0076FB), Color(0xFF7C5CFF), Color(0xFF22D3EE)],
  );

  /// The Demo account card on Home: white text reads at least 4.6:1 on its
  /// brightest stop and 7:1 or more on the rest.
  static const hero = RadialGradient(
    center: Alignment.topRight,
    radius: 1.35,
    colors: [Color(0xFF1570E6), Color(0xFF0A4FB8), Color(0xFF01224A)],
    stops: [0, 0.38, 0.8],
  );

  /// The sign-in screen.
  static const splash = RadialGradient(
    center: Alignment(0, -0.52),
    radius: 1.1,
    colors: [Color(0xFF0A4FB8), Color(0xFF02163A), Color(0xFF010A1C)],
    stops: [0, 0.58, 1],
  );

  /// The logo navy.
  static const navy = Color(0xFF01224A);

  /// The faint diamond facets on the Demo card and the sign-in screen
  /// (outline and fill; the painter sets their low alpha).
  static const facetLine = Color(0xFF7FB8FF);
  static const facetFill = Color(0xFF3D9BFF);

  /// The drop shadow under the diamond Trade tab (v4 mockup:
  /// `0 6px 16px rgba(0,118,251,.32)`); a shadow, not a glow.
  static const brandShadow = BoxShadow(
    color: Color(0x520076FB),
    blurRadius: 14,
    offset: Offset(0, 5),
  );
}

/// Type of visual language v4 (D-168): Inter, one large figure a screen.
abstract final class CpText {
  /// The bundled family (`assets/fonts`, SIL OFL 1.1).
  static const family = 'Inter';

  static const tabular = [FontFeature.tabularFigures()];

  /// Figures that line up in columns.
  static TextStyle numbers(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(fontFeatures: tabular);

  /// The one large figure of a screen (equity, price).
  static const display = TextStyle(
    fontFamily: family,
    fontSize: 34,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.85,
    height: 1.15,
    fontFeatures: tabular,
  );

  /// Screen titles.
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.56,
    height: 1.2,
  );

  /// Upper-case section labels.
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.88,
    height: 1.3,
  );

  /// The Material text theme in Inter. Sizes stay Material's so screens not
  /// yet restyled keep their layout; restyled screens use [display],
  /// [title] and [label] (T-167 P3…P8).
  static TextTheme textTheme(TextTheme base, Color text) => base
      .apply(fontFamily: family, bodyColor: text, displayColor: text)
      .copyWith(
        displaySmall: display.copyWith(color: text),
        headlineMedium: title.copyWith(color: text),
      );
}

/// Colours over photos, videos and the chart's web view (D-168): the same in
/// both themes, since a photo is as light or dark as it is.
abstract final class CpOverlay {
  /// Nothing drawn: an unselected tab's marker, a web view's own ground.
  static const Color clear = Color(0x00000000);

  /// Behind a control on a photo or video (play, remove).
  static const Color control = Color(0x8A000000);

  /// Behind a caption on a photo.
  static const Color caption = Color(0x73000000);

  /// The full-screen photo viewer.
  static const Color viewer = Color(0xFF000000);

  /// Icons and words over the colours above.
  static const Color onOverlay = Color(0xFFFFFFFF);
}
