import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// The Demo account card on Home and other brand moments (D-168): the hero
/// gradient with a faint diamond facet pattern; white text reads at least
/// 4.5:1 on every stop of it.
class BrandHero extends StatelessWidget {
  const BrandHero({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 12),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(CpRadius.card),
    child: DecoratedBox(
      decoration: const BoxDecoration(gradient: CpGradients.hero),
      child: CustomPaint(
        painter: const FacetPainter(seed: 3),
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: context.cp.onBrandFill),
            child: IconTheme.merge(
              data: IconThemeData(color: context.cp.onBrandFill),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Faint outlined diamonds, the logo's shape, scattered from [seed] so the
/// pattern is the same on every frame (no animation).
class FacetPainter extends CustomPainter {
  const FacetPainter({required this.seed, this.count = 8, this.opacity = 1});

  final int seed;
  final int count;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final fill = Paint();
    for (var i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final s = 30 + random.nextDouble() * 80;
      final w = s * 0.55;
      final diamond = Path()
        ..moveTo(x, y - s)
        ..lineTo(x + w, y)
        ..lineTo(x, y + s)
        ..lineTo(x - w, y)
        ..close();
      line.color = CpGradients.facetLine.withValues(
        alpha: (0.05 + random.nextDouble() * 0.08) * opacity,
      );
      canvas.drawPath(diamond, line);
      final facet = Path()
        ..moveTo(x, y - s)
        ..lineTo(x + w, y)
        ..lineTo(x, y)
        ..close();
      fill.color = CpGradients.facetFill.withValues(
        alpha: (0.01 + random.nextDouble() * 0.02) * opacity,
      );
      canvas.drawPath(facet, fill);
    }
  }

  @override
  bool shouldRepaint(FacetPainter old) =>
      old.seed != seed || old.count != count || old.opacity != opacity;
}

/// A box with a gradient outline (the Premium plan, D-168).
class GradientBorder extends StatelessWidget {
  const GradientBorder({
    required this.child,
    this.gradient = CpGradients.premium,
    this.width = 1.5,
    this.radius = CpRadius.card,
    super.key,
  });

  final Widget child;
  final Gradient gradient;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Padding(
      padding: EdgeInsets.all(width),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.cp.bg,
          borderRadius: BorderRadius.circular(radius - width),
        ),
        child: child,
      ),
    ),
  );
}

/// The primary action in the button gradient (white text 4.6:1 or more):
/// 48 dp, a spinner while [loading], dimmed when [onPressed] is null.
class GradientButton extends StatelessWidget {
  const GradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final on = context.cp.onBrandFill;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: CpGradients.button,
            borderRadius: BorderRadius.circular(CpRadius.button),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(CpRadius.button),
              onTap: enabled ? onPressed : null,
              child: SizedBox(
                height: 48,
                child: Center(
                  child: loading
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: on,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icon != null) ...[
                              Icon(icon, size: 18, color: on),
                              const SizedBox(width: 7),
                            ],
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: CpText.family,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: on,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The Trade tab's mark (D-168): a diamond in the brand gradient that rises
/// above the bar. It paints outside the icon slot without changing the
/// bar's layout or touch target.
class DiamondTabIcon extends StatelessWidget {
  const DiamondTabIcon({required this.icon, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 24,
    child: OverflowBox(
      maxWidth: 48,
      maxHeight: 48,
      child: Transform.translate(
        offset: const Offset(0, -9),
        child: Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: CpGradients.brand,
              borderRadius: BorderRadius.circular(CpRadius.input),
              boxShadow: const [CpGradients.brandShadow],
            ),
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: Icon(icon, size: 18, color: context.cp.onBrandFill),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A grey block that stands in for text while it loads.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    required this.width,
    this.height = 12,
    this.radius = 6,
    super.key,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.cp.raised,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
