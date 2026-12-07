import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// The share of a balance an order uses, in fixed steps (0, 25, 50, 75,
/// 100 %) marked by diamonds (D-168). One slider for screen readers; each
/// diamond is also a 48 dp touch target.
class DiamondSlider extends StatelessWidget {
  const DiamondSlider({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.steps = const [0, 25, 50, 75, 100],
    this.color,
    super.key,
  });

  /// The selected step (one of [steps]), or null for none.
  final int? value;
  final ValueChanged<int> onChanged;
  final List<int> steps;

  /// The filled colour: up for a buy, down for a sell.
  final Color? color;
  final String semanticLabel;

  int get _index => value == null ? -1 : steps.indexOf(value!);

  void _move(int delta) {
    final next = (_index + delta).clamp(0, steps.length - 1);
    if (next != _index) onChanged(steps[next]);
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final fill = color ?? cp.positive;
    final current = _index;
    // The step labels grow with the system text size; the row grows with
    // them and never drops under a 48 dp touch target.
    final labelHeight = MediaQuery.textScalerOf(context).scale(10) * 1.5;
    final height = math.max(48.0, 26 + labelHeight + 2);
    return Semantics(
      slider: true,
      label: semanticLabel,
      value: value == null ? '' : '${value!}%',
      increasedValue: current + 1 < steps.length
          ? '${steps[current + 1]}%'
          : null,
      decreasedValue: current > 0 ? '${steps[current - 1]}%' : null,
      onIncrease: () => _move(1),
      onDecrease: () => _move(-1),
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, box) {
              const inset = 12.0;
              final span = box.maxWidth - 2 * inset;
              double xOf(int i) => inset + span * i / (steps.length - 1);
              final filledTo = current < 0 ? null : xOf(current);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: inset,
                    right: inset,
                    top: 15,
                    height: 2,
                    child: ColoredBox(color: cp.borderStrong),
                  ),
                  if (filledTo != null)
                    Positioned(
                      left: inset,
                      width: filledTo - inset,
                      top: 15,
                      height: 2,
                      child: ColoredBox(color: fill),
                    ),
                  for (final (i, step) in steps.indexed)
                    Positioned(
                      left: xOf(i) - 24,
                      top: 0,
                      width: 48,
                      height: height,
                      child: GestureDetector(
                        key: Key('diamond-step-$step'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onChanged(step);
                        },
                        child: Column(
                          children: [
                            const SizedBox(height: 9),
                            Transform.rotate(
                              angle: 0.785398,
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: i <= current ? fill : cp.bg,
                                  borderRadius: BorderRadius.circular(
                                    CpRadius.bar,
                                  ),
                                  border: Border.all(
                                    color: i <= current
                                        ? fill
                                        : cp.borderStrong,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            // One line under its diamond: Inter at 130 %
                            // fits the 48 dp slot; a larger size shrinks the
                            // label rather than wrapping it.
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$step%',
                                maxLines: 1,
                                softWrap: false,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(fontSize: 10, color: cp.faint),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
