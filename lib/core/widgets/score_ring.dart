import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// A setup score (BR-13) as a ring in the brand gradient (D-168): the
/// number in the middle, "/ 100" under it when [large]. A null score (fewer
/// than 200 closed candles) draws a dashed ring and a dash.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    required this.score,
    required this.semanticLabel,
    this.size = 40,
    this.large = false,
    this.valueKey,
    super.key,
  });

  /// A key on the number, for a caller that reads it back.
  final Key? valueKey;

  /// 0–100, or null when there is no score.
  final int? score;

  /// What a screen reader says, e.g. "Setup score 72 of 100".
  final String semanticLabel;
  final double size;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final value = score;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            fraction: value == null ? null : value.clamp(0, 100) / 100,
            track: cp.borderStrong,
            stroke: large ? 7 : 3.5,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value?.toString() ?? '–',
                  key: valueKey,
                  style: CpText.numbers(
                    TextStyle(
                      fontFamily: CpText.family,
                      fontSize: large ? size * 0.28 : size * 0.32,
                      fontWeight: FontWeight.w600,
                      color: value == null ? cp.faint : cp.text,
                      height: 1.1,
                    ),
                  ),
                ),
                if (large && value != null)
                  Text(
                    '/ 100',
                    style: TextStyle(
                      fontFamily: CpText.family,
                      fontSize: 10,
                      color: cp.muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.track,
    required this.stroke,
  });

  final double? fraction;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ring = rect.deflate(stroke / 2 + 1);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    final value = fraction;
    if (value == null) {
      // Dashed: no score yet.
      const dashes = 24;
      const sweep = 2 * math.pi / dashes;
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(ring, i * sweep, sweep * 0.5, false, trackPaint);
      }
      return;
    }
    canvas.drawArc(ring, 0, 2 * math.pi, false, trackPaint);
    if (value <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = CpGradients.brand.createShader(rect);
    canvas.drawArc(ring, -math.pi / 2, 2 * math.pi * value, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.track != track || old.stroke != stroke;
}

/// A thin bar for one score component (Trend, Momentum…), brand gradient.
class ScoreBar extends StatelessWidget {
  const ScoreBar({required this.fraction, super.key});

  /// 0–1.
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    return ClipRRect(
      borderRadius: BorderRadius.circular(CpRadius.bar),
      child: SizedBox(
        height: 5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: cp.borderStrong),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: fraction.clamp(0, 1),
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: CpGradients.brand),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
