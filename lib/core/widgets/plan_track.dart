import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// Where the price sits between a plan's stop loss and take profit (D-168):
/// the loss zone in red, the profit zone in green, a marker at the price.
/// A short plan reads TP on the left, SL on the right, so the profit side is
/// always where its label says. Labels are drawn by the caller.
class PlanTrack extends StatelessWidget {
  const PlanTrack({
    required this.position,
    required this.semanticLabel,
    this.short = false,
    this.lossZone = 0.28,
    this.profitZone = 0.3,
    super.key,
  });

  /// 0 at the left end, 1 at the right end; clamped.
  final double position;
  final bool short;

  /// Share of the track drawn as the loss / profit zone at each end.
  final double lossZone;
  final double profitZone;

  /// What a screen reader says, e.g. "61% of the way to take profit".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final left = short ? cp.positive : cp.negative;
    final right = short ? cp.negative : cp.positive;
    final leftShare = short ? profitZone : lossZone;
    final rightShare = short ? lossZone : profitZone;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        height: 14,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final x = position.clamp(0.0, 1.0) * width;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 4.5,
                  height: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(CpRadius.bar),
                    child: Row(
                      children: [
                        Expanded(
                          flex: (leftShare * 100).round(),
                          child: ColoredBox(color: left),
                        ),
                        Expanded(
                          flex: ((1 - leftShare - rightShare) * 100).round(),
                          child: ColoredBox(color: cp.borderStrong),
                        ),
                        Expanded(
                          flex: (rightShare * 100).round(),
                          child: ColoredBox(color: right),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: x - 7,
                  top: 0,
                  width: 14,
                  height: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cp.bg,
                      shape: BoxShape.circle,
                      border: Border.all(color: cp.primary, width: 2.5),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The three level labels under a [PlanTrack].
class PlanTrackLabels extends StatelessWidget {
  const PlanTrackLabels({
    required this.left,
    required this.middle,
    required this.right,
    super.key,
  });

  final String left;
  final String middle;
  final String right;

  @override
  Widget build(BuildContext context) {
    final style = CpText.numbers(
      Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(fontSize: 11, color: context.cp.faint),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(child: Text(left, style: style, maxLines: 1)),
          Expanded(
            child: Text(
              middle,
              style: style,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              right,
              style: style,
              maxLines: 1,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

/// Where [now] sits on a plan's track and the share of the loss and profit
/// zones (D-168), from the plan's levels as decimal strings: the loss zone
/// runs from SL to the entry, the profit zone is the last part before TP. A
/// short plan reads TP on the left. Null when a level is not a number or SL
/// and TP coincide. For drawing only: no money is worked out with doubles.
({double position, double loss, double profit, bool short})?
planTrackPlacement({
  required String? stop,
  required String? entry,
  required String? target,
  required bool short,
  String? now,
}) {
  final sl = double.tryParse(stop ?? '');
  final tp = double.tryParse(target ?? '');
  final en = double.tryParse(entry ?? '');
  if (sl == null || tp == null || en == null || sl == tp) return null;
  final left = short ? tp : sl;
  final right = short ? sl : tp;
  double share(double value) => ((value - left) / (right - left)).clamp(0, 1);
  final entryShare = share(en);
  final loss = (short ? 1 - entryShare : entryShare).clamp(0.1, 0.6);
  return (
    position: share(double.tryParse(now ?? '') ?? en),
    loss: loss,
    profit: math.max(0.1, math.min(0.4, (1 - loss) * 0.4)),
    short: short,
  );
}
